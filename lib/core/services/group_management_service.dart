import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import '../models/group_model.dart';
import '../services/firebase_service.dart';
import '../services/rotfund_engine_service.dart';

/// Group Management Service - Create, join, manage groups
class GroupManagementService {
  static final Logger _logger = Logger();
  static final FirebaseFirestore _firestore = FirebaseService.firestore;
  static const _uuid = Uuid();

  /// Create a new group
  static Future<GroupModel?> createGroup({
    required String adminId,
    required String name,
    String description = '',
    required CycleType cycleType,
    required double contributionAmount,
    required int cycleLength,
    Map<String, dynamic>? rules,
    bool requiresApproval = true,
  }) async {
    try {
      final groupId = _uuid.v4();
      final inviteLink = _generateInviteLink(groupId);
      final now = DateTime.now();

      // Create payout order (round-robin by default)
      // This will be set when members join

      final group = GroupModel(
        id: groupId,
        name: name,
        description: description,
        adminId: adminId,
        adminIds: [adminId],
        cycleType: cycleType,
        contributionAmount: contributionAmount,
        cycleLength: cycleLength,
        currentCycle: 0,
        memberIds: [adminId], // Admin is first member
        rules: rules ?? _getDefaultRules(),
        inviteLink: inviteLink,
        requiresApproval: requiresApproval,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection('groups')
          .doc(groupId)
          .set(group.toFirestore());

      // Add admin to group_members collection
      await _firestore.collection('group_members').add({
        'userId': adminId,
        'groupId': groupId,
        'role': 'admin',
        'joinDate': Timestamp.fromDate(now),
        'status': 'active',
      });

      _logger.i(
        'Group created successfully: groupId=$groupId, adminId=$adminId',
      );

      return group;
    } catch (e) {
      _logger.e('Error creating group: $e');
      return null;
    }
  }

  /// Join group via invite link
  static Future<bool> joinGroupByInvite({
    required String userId,
    required String inviteLink,
  }) async {
    try {
      // Find group by invite link
      final groupsSnapshot = await _firestore
          .collection('groups')
          .where('inviteLink', isEqualTo: inviteLink)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (groupsSnapshot.docs.isEmpty) {
        _logger.w('Group not found for invite link');
        return false;
      }

      final groupDoc = groupsSnapshot.docs.first;
      final group = GroupModel.fromFirestore(groupDoc);

      // Check if user is already a member
      if (group.memberIds.contains(userId)) {
        _logger.w('User already a member of group');
        return true;
      }

      if (group.requiresApproval) {
        // Create join request
        await _firestore.collection('group_join_requests').add({
          'userId': userId,
          'groupId': group.id,
          'status': 'pending',
          'requestedAt': FieldValue.serverTimestamp(),
        });
        _logger.i('Join request created: userId=$userId, groupId=${group.id}');
        return true;
      } else {
        // Auto-approve
        return await _addMemberToGroup(userId: userId, groupId: group.id);
      }
    } catch (e) {
      _logger.e('Error joining group: $e');
      return false;
    }
  }

  /// Approve join request
  static Future<bool> approveJoinRequest({
    required String adminId,
    required String requestId,
  }) async {
    try {
      final requestDoc = await _firestore
          .collection('group_join_requests')
          .doc(requestId)
          .get();

      if (!requestDoc.exists) {
        return false;
      }

      final request = requestDoc.data()!;
      final userId = request['userId'] as String;
      final groupId = request['groupId'] as String;

      // Verify admin
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      final group = GroupModel.fromFirestore(groupDoc);

      if (!group.adminIds.contains(adminId)) {
        _logger.w('User is not an admin');
        return false;
      }

      // Add member
      final success = await _addMemberToGroup(userId: userId, groupId: groupId);

      if (success) {
        // Update request status
        await requestDoc.reference.update({
          'status': 'approved',
          'approvedBy': adminId,
          'approvedAt': FieldValue.serverTimestamp(),
        });
      }

      return success;
    } catch (e) {
      _logger.e('Error approving join request: $e');
      return false;
    }
  }

  /// Add member to group
  static Future<bool> _addMemberToGroup({
    required String userId,
    required String groupId,
  }) async {
    try {
      final groupRef = _firestore.collection('groups').doc(groupId);
      final groupDoc = await groupRef.get();

      if (!groupDoc.exists) {
        return false;
      }

      final group = GroupModel.fromFirestore(groupDoc);

      // Add to member list
      final updatedMemberIds = [...group.memberIds, userId];
      await groupRef.update({
        'memberIds': updatedMemberIds,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Add to group_members collection
      await _firestore.collection('group_members').add({
        'userId': userId,
        'groupId': groupId,
        'role': 'member',
        'joinDate': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      // Update payout order if needed
      if (group.payoutOrder == null || group.payoutOrder!.isEmpty) {
        await groupRef.update({'payoutOrder': updatedMemberIds.join(',')});
      }

      _logger.i('Member added to group: userId=$userId, groupId=$groupId');

      // If this is the first member after admin, start first cycle
      if (updatedMemberIds.length == 2 && group.currentCycle == 0) {
        await RotFUNDEngineService.startNewCycle(
          groupId: groupId,
          cycleNumber: 1,
        );
      }

      return true;
    } catch (e) {
      _logger.e('Error adding member to group: $e');
      return false;
    }
  }

  /// Start group cycles (called when group is ready)
  static Future<bool> startGroupCycles(String groupId) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) {
        return false;
      }

      final group = GroupModel.fromFirestore(groupDoc);

      if (group.memberIds.length < 2) {
        _logger.w('Group needs at least 2 members to start');
        return false;
      }

      if (group.currentCycle > 0) {
        _logger.w('Group cycles already started');
        return false;
      }

      // Start first cycle
      await RotFUNDEngineService.startNewCycle(
        groupId: groupId,
        cycleNumber: 1,
      );

      return true;
    } catch (e) {
      _logger.e('Error starting group cycles: $e');
      return false;
    }
  }

  /// Update group rules
  static Future<bool> updateGroupRules({
    required String groupId,
    required String adminId,
    required Map<String, dynamic> rules,
  }) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      final group = GroupModel.fromFirestore(groupDoc);

      if (!group.adminIds.contains(adminId)) {
        _logger.w('User is not an admin');
        return false;
      }

      await _firestore.collection('groups').doc(groupId).update({
        'rules': rules,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      _logger.e('Error updating group rules: $e');
      return false;
    }
  }

  /// Update payout order
  static Future<bool> updatePayoutOrder({
    required String groupId,
    required String adminId,
    required List<String> payoutOrder,
  }) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      final group = GroupModel.fromFirestore(groupDoc);

      if (!group.adminIds.contains(adminId)) {
        _logger.w('User is not an admin');
        return false;
      }

      // Validate all members are in the order
      if (payoutOrder.length != group.memberIds.length ||
          !payoutOrder.every((id) => group.memberIds.contains(id))) {
        _logger.w('Invalid payout order');
        return false;
      }

      await _firestore.collection('groups').doc(groupId).update({
        'payoutOrder': payoutOrder.join(','),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      _logger.e('Error updating payout order: $e');
      return false;
    }
  }

  static String _generateInviteLink(String groupId) {
    return 'rotfund://group/$groupId';
  }

  static Map<String, dynamic> _getDefaultRules() {
    return {
      'penaltyPercentage': 5.0, // 5% of contribution amount
      'penaltyDistribution': {'group': 70.0, 'app': 30.0},
      'paymentDeadlineDays': 1, // Days before cycle ends
      'lockOnDefault': true,
      'maxDefaultsBeforeRemoval': 3,
    };
  }
}
