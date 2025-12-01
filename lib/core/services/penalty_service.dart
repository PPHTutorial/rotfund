import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../models/penalty_model.dart';
import '../models/contribution_model.dart';
import '../models/group_model.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';
import '../services/user_management_service.dart';

/// Penalty Service - Handles late payments, defaults, and penalty distribution
class PenaltyService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;

  /// Check for late contributions and apply penalties
  static Future<void> checkAndApplyPenalties(String cycleId) async {
    try {
      final cycleDoc = await _firestore.collection('cycles').doc(cycleId).get();
      if (!cycleDoc.exists) return;

      final contributionsSnapshot = await _firestore
          .collection('contributions')
          .where('cycleId', isEqualTo: cycleId)
          .where('status', isEqualTo: 'pending')
          .get();

      final now = DateTime.now();

      for (final doc in contributionsSnapshot.docs) {
        final contribution = ContributionModel.fromFirestore(doc);

        if (contribution.deadline != null &&
            now.isAfter(contribution.deadline!)) {
          // Contribution is late
          await _applyLatePenalty(contribution);
        }
      }

      _logger.i('Penalty check completed: cycleId=$cycleId');
    } catch (e) {
      _logger.e('Error checking penalties: $e');
    }
  }

  /// Apply late penalty to a contribution
  static Future<bool> _applyLatePenalty(ContributionModel contribution) async {
    try {
      // Get group to calculate penalty
      final groupDoc = await _firestore
          .collection('groups')
          .doc(contribution.groupId)
          .get();
      final group = GroupModel.fromFirestore(groupDoc);

      final rules = group.rules;
      final penaltyPercentage = (rules['penaltyPercentage'] ?? 5.0) as double;
      final penaltyAmount = contribution.amount * (penaltyPercentage / 100);

      // Calculate distribution (70% group, 30% app)
      final distribution =
          rules['penaltyDistribution'] as Map<String, dynamic>? ??
          {'group': 70.0, 'app': 30.0};
      final groupShare =
          penaltyAmount * ((distribution['group'] ?? 70.0) as double) / 100;
      final appShare =
          penaltyAmount * ((distribution['app'] ?? 30.0) as double) / 100;

      // Create penalty record
      final penaltyRef = _firestore.collection('penalties').doc();
      final penalty = PenaltyModel(
        id: penaltyRef.id,
        userId: contribution.userId,
        groupId: contribution.groupId,
        cycleId: contribution.cycleId,
        contributionId: contribution.id,
        reason: 'late_payment',
        amount: penaltyAmount,
        groupShare: groupShare,
        appShare: appShare,
        status: PenaltyStatus.applied,
        appliedAt: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await penaltyRef.set(penalty.toFirestore());

      // Update contribution status
      await _firestore.collection('contributions').doc(contribution.id).update({
        'status': 'late',
        'isLate': true,
        'lateFee': penaltyAmount,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update user trust score and streak
      await UserManagementService.updateContributionStreak(
        contribution.userId,
        false, // Not paid on time
      );

      // Distribute penalty
      await _distributePenalty(penalty);

      // Send notification
      await NotificationService.showLocalNotification(
        id: penaltyRef.id.hashCode,
        title: 'Late Payment Penalty',
        body:
            'A penalty of ${penaltyAmount.toStringAsFixed(2)} has been applied for late payment.',
      );

      // Check if user should be locked
      await _checkAndLockUser(contribution.userId, contribution.groupId);

      _logger.i(
        'Penalty applied: penaltyId=${penaltyRef.id}, userId=${contribution.userId}, amount=$penaltyAmount',
      );

      return true;
    } catch (e) {
      _logger.e('Error applying penalty: $e');
      return false;
    }
  }

  /// Distribute penalty (70% to group, 30% to app)
  static Future<void> _distributePenalty(PenaltyModel penalty) async {
    try {
      // Update group balance
      await _firestore.collection('groups').doc(penalty.groupId).update({
        'groupBalance': FieldValue.increment(penalty.groupShare),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update app revenue (you can track this separately)
      await _firestore.collection('app_revenue').add({
        'type': 'penalty',
        'amount': penalty.appShare,
        'penaltyId': penalty.id,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update penalty status
      await _firestore.collection('penalties').doc(penalty.id).update({
        'status': 'distributed',
        'distributedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _logger.i(
        'Penalty distributed: penaltyId=${penalty.id}, groupShare=${penalty.groupShare}, appShare=${penalty.appShare}',
      );
    } catch (e) {
      _logger.e('Error distributing penalty: $e');
    }
  }

  /// Check if user should be locked from next cycle
  static Future<void> _checkAndLockUser(String userId, String groupId) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      final group = GroupModel.fromFirestore(groupDoc);

      final rules = group.rules;
      final lockOnDefault = rules['lockOnDefault'] ?? true;

      if (!lockOnDefault) return;

      // Count defaults in recent cycles
      final recentCycles = await _firestore
          .collection('cycles')
          .where('groupId', isEqualTo: groupId)
          .orderBy('cycleNumber', descending: true)
          .limit(3)
          .get();

      int defaultCount = 0;
      for (final cycleDoc in recentCycles.docs) {
        final contributions = await _firestore
            .collection('contributions')
            .where('userId', isEqualTo: userId)
            .where('cycleId', isEqualTo: cycleDoc.id)
            .where('status', whereIn: ['late', 'defaulted'])
            .get();

        if (contributions.docs.isNotEmpty) {
          defaultCount++;
        }
      }

      final maxDefaults = rules['maxDefaultsBeforeRemoval'] ?? 3;
      if (defaultCount >= maxDefaults) {
        // Lock user from next cycle
        await _firestore
            .collection('group_member_locks')
            .doc('${groupId}_$userId')
            .set({
              'userId': userId,
              'groupId': groupId,
              'locked': true,
              'reason': 'excessive_defaults',
              'defaultCount': defaultCount,
              'lockedAt': FieldValue.serverTimestamp(),
            });

        _logger.w('User locked from group: userId=$userId, groupId=$groupId');
      }
    } catch (e) {
      _logger.e('Error checking user lock: $e');
    }
  }

  /// Check if user is locked from participating
  static Future<bool> isUserLocked(String userId, String groupId) async {
    try {
      final lockDoc = await _firestore
          .collection('group_member_locks')
          .doc('${groupId}_$userId')
          .get();

      if (!lockDoc.exists) return false;

      final lock = lockDoc.data()!;
      return lock['locked'] == true;
    } catch (e) {
      _logger.e('Error checking user lock: $e');
      return false;
    }
  }

  /// Unlock user (admin action)
  static Future<bool> unlockUser({
    required String adminId,
    required String userId,
    required String groupId,
  }) async {
    try {
      // Verify admin
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      final group = GroupModel.fromFirestore(groupDoc);

      if (!group.adminIds.contains(adminId)) {
        return false;
      }

      await _firestore
          .collection('group_member_locks')
          .doc('${groupId}_$userId')
          .update({
            'locked': false,
            'unlockedBy': adminId,
            'unlockedAt': FieldValue.serverTimestamp(),
          });

      return true;
    } catch (e) {
      _logger.e('Error unlocking user: $e');
      return false;
    }
  }
}
