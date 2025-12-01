import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../models/group_model.dart';
import '../models/cycle_model.dart';
import '../models/contribution_model.dart';
import '../models/payout_model.dart';
import '../services/firebase_service.dart';

/// RotFUND Engine - The core automation system for managing rotating fund cycles
class RotFUNDEngineService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;

  /// Start a new cycle for a group
  static Future<CycleModel?> startNewCycle({
    required String groupId,
    required int cycleNumber,
  }) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) {
        _logger.e('Group not found: $groupId');
        return null;
      }

      final group = GroupModel.fromFirestore(groupDoc);
      final now = DateTime.now();
      final daysPerCycle = group.daysPerCycle;
      final endDate = now.add(Duration(days: daysPerCycle));
      final paymentDeadline = now.add(Duration(days: daysPerCycle - 1));

      // Determine payout user based on payout order
      final payoutUserId = _getPayoutUserForCycle(group, cycleNumber);

      // Create cycle document
      final cycleRef = _firestore.collection('cycles').doc();
      final cycle = CycleModel(
        id: cycleRef.id,
        groupId: groupId,
        cycleNumber: cycleNumber,
        status: CycleStatus.active,
        startDate: now,
        endDate: endDate,
        paymentDeadline: paymentDeadline,
        payoutUserId: payoutUserId,
        totalMembers: group.memberIds.length,
        createdAt: now,
        updatedAt: now,
      );

      await cycleRef.set(cycle.toFirestore());

      // Create contribution records for all members
      await _createContributionsForCycle(cycle, group);

      // Update group
      await _firestore.collection('groups').doc(groupId).update({
        'currentCycle': cycleNumber,
        'cycleStartDate': Timestamp.fromDate(now),
        'cycleEndDate': Timestamp.fromDate(endDate),
        'updatedAt': Timestamp.fromDate(now),
      });

      _logger.i(
        'New cycle started: groupId=$groupId, cycleNumber=$cycleNumber, payoutUserId=$payoutUserId',
      );

      return cycle;
    } catch (e) {
      _logger.e('Error starting new cycle: $e');
      return null;
    }
  }

  /// Complete a cycle and start the next one
  static Future<bool> completeCycle({
    required String groupId,
    required String cycleId,
  }) async {
    try {
      final cycleDoc = await _firestore.collection('cycles').doc(cycleId).get();
      if (!cycleDoc.exists) {
        _logger.e('Cycle not found: $cycleId');
        return false;
      }

      final cycle = CycleModel.fromFirestore(cycleDoc);
      if (cycle.status != CycleStatus.active) {
        _logger.w('Cycle is not active: $cycleId');
        return false;
      }

      final now = DateTime.now();

      // Process payout if not already done
      if (cycle.payoutUserId != null && cycle.totalPayout == 0) {
        await _processPayout(cycle);
      }

      // Update cycle status
      await _firestore.collection('cycles').doc(cycleId).update({
        'status': 'completed',
        'completedAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      // Check if there are more cycles
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      final group = GroupModel.fromFirestore(groupDoc);

      if (cycle.cycleNumber < group.cycleLength) {
        // Start next cycle
        await startNewCycle(
          groupId: groupId,
          cycleNumber: cycle.cycleNumber + 1,
        );
      } else {
        // All cycles completed
        await _firestore.collection('groups').doc(groupId).update({
          'isActive': false,
          'updatedAt': Timestamp.fromDate(now),
        });
        _logger.i('All cycles completed for group: $groupId');
      }

      return true;
    } catch (e) {
      _logger.e('Error completing cycle: $e');
      return false;
    }
  }

  /// Get payout user for a specific cycle based on payout order
  static String? _getPayoutUserForCycle(GroupModel group, int cycleNumber) {
    if (group.payoutOrder == null || group.payoutOrder!.isEmpty) {
      // Default: round-robin based on member order
      final index = (cycleNumber - 1) % group.memberIds.length;
      return group.memberIds[index];
    }

    try {
      final order = List<String>.from((group.payoutOrder as String).split(','));
      final index = (cycleNumber - 1) % order.length;
      return order[index];
    } catch (e) {
      _logger.e('Error parsing payout order: $e');
      final index = (cycleNumber - 1) % group.memberIds.length;
      return group.memberIds[index];
    }
  }

  /// Create contribution records for all group members
  static Future<void> _createContributionsForCycle(
    CycleModel cycle,
    GroupModel group,
  ) async {
    final batch = _firestore.batch();
    final now = DateTime.now();

    for (final memberId in group.memberIds) {
      final contributionRef = _firestore.collection('contributions').doc();
      final contribution = ContributionModel(
        id: contributionRef.id,
        userId: memberId,
        groupId: group.id,
        cycleId: cycle.id,
        amount: group.contributionAmount,
        status: ContributionStatus.pending,
        deadline: cycle.paymentDeadline,
        createdAt: now,
        updatedAt: now,
      );

      batch.set(contributionRef, contribution.toFirestore());
    }

    await batch.commit();
    _logger.i(
      'Contributions created for cycle: cycleId=${cycle.id}, count=${group.memberIds.length}',
    );
  }

  /// Process payout for cycle winner
  static Future<bool> _processPayout(CycleModel cycle) async {
    try {
      if (cycle.payoutUserId == null) {
        _logger.w('No payout user for cycle: ${cycle.id}');
        return false;
      }

      // Calculate total payout (all contributions minus any penalties)
      // Note: Requires composite index on (cycleId, status)
      final contributionsSnapshot = await _firestore
          .collection('contributions')
          .where('cycleId', isEqualTo: cycle.id)
          .where('status', isEqualTo: 'paid')
          .get();

      double totalAmount = 0.0;
      for (final doc in contributionsSnapshot.docs) {
        final contribution = ContributionModel.fromFirestore(doc);
        totalAmount += contribution.amount;
      }

      // Create payout record
      final payoutRef = _firestore.collection('payouts').doc();
      final payout = PayoutModel(
        id: payoutRef.id,
        userId: cycle.payoutUserId!,
        groupId: cycle.groupId,
        cycleId: cycle.id,
        amount: totalAmount,
        status: PayoutStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await payoutRef.set(payout.toFirestore());

      // Update cycle
      await _firestore.collection('cycles').doc(cycle.id).update({
        'totalPayout': totalAmount,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      _logger.i(
        'Payout processed: payoutId=${payoutRef.id}, userId=${cycle.payoutUserId}, amount=$totalAmount',
      );

      return true;
    } catch (e) {
      _logger.e('Error processing payout: $e');
      return false;
    }
  }

  /// Check and process overdue cycles
  static Future<void> checkOverdueCycles() async {
    try {
      final now = DateTime.now();
      // Note: Requires composite index on (status, endDate)
      final overdueCycles = await _firestore
          .collection('cycles')
          .where('status', isEqualTo: 'active')
          .where('endDate', isLessThan: Timestamp.fromDate(now))
          .get();

      for (final doc in overdueCycles.docs) {
        final cycle = CycleModel.fromFirestore(doc);
        _logger.w(
          'Overdue cycle detected: cycleId=${cycle.id}, groupId=${cycle.groupId}',
        );

        // Auto-complete overdue cycle
        await completeCycle(groupId: cycle.groupId, cycleId: cycle.id);
      }
    } catch (e) {
      _logger.e('Error checking overdue cycles: $e');
    }
  }

  /// Get cycle summary
  static Future<Map<String, dynamic>?> getCycleSummary(String cycleId) async {
    try {
      final cycleDoc = await _firestore.collection('cycles').doc(cycleId).get();
      if (!cycleDoc.exists) return null;

      final cycle = CycleModel.fromFirestore(cycleDoc);

      // Get contributions
      final contributionsSnapshot = await _firestore
          .collection('contributions')
          .where('cycleId', isEqualTo: cycleId)
          .get();

      final contributions = contributionsSnapshot.docs
          .map((doc) => ContributionModel.fromFirestore(doc))
          .toList();

      final paidCount = contributions.where((c) => c.isPaid).length;
      final pendingCount = contributions.where((c) => !c.isPaid).length;
      final totalCollected = contributions
          .where((c) => c.isPaid)
          .fold(0.0, (sum, c) => sum + c.amount);

      return {
        'cycle': cycle.toFirestore(),
        'totalMembers': cycle.totalMembers,
        'paidMembers': paidCount,
        'pendingMembers': pendingCount,
        'totalCollected': totalCollected,
        'expectedAmount': cycle.totalMembers * cycle.totalContributions,
        'payoutAmount': cycle.totalPayout,
        'payoutUser': cycle.payoutUserId,
      };
    } catch (e) {
      _logger.e('Error getting cycle summary: $e');
      return null;
    }
  }
}
