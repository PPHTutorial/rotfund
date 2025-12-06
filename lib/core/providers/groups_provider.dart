import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/group_management_service.dart';
import '../services/firebase_service.dart';
import '../models/group_model.dart';
import 'app_providers.dart';

/// Groups list provider
final groupsProvider =
    StateNotifierProvider<
      GroupsNotifier,
      AsyncValue<List<Map<String, dynamic>>>
    >((ref) {
      final userAsync = ref.watch(firebaseUserProvider);
      final user = userAsync.valueOrNull;
      return GroupsNotifier(user?.uid);
    });

class GroupsNotifier
    extends StateNotifier<AsyncValue<List<Map<String, dynamic>>>> {
  final String? userId;
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  GroupsNotifier(this.userId) : super(const AsyncValue.loading()) {
    if (userId != null) {
      loadGroups();
    } else {
      state = const AsyncValue.data([]);
    }
  }

  Future<void> loadGroups() async {
    if (userId == null) return;

    try {
      state = const AsyncValue.loading();

      // Query groups where user is a member
      final groupsSnapshot = await _firestore
          .collection('groups')
          .where('memberIds', arrayContains: userId)
          .orderBy('createdAt', descending: true)
          .get();

      final groups = groupsSnapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'description': data['description'] ?? '',
          'memberIds': data['memberIds'] ?? [],
          'contributionAmount': (data['contributionAmount'] ?? 0.0).toDouble(),
          'cycleType': data['cycleType'] ?? 'monthly',
          'cycleLength': data['cycleLength'] ?? 0,
          'currentCycle': data['currentCycle'] ?? 0,
          'isActive': data['isActive'] ?? true,
          'adminId': data['adminId'] ?? '',
        };
      }).toList();

      state = AsyncValue.data(groups);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> createGroup({
    required String name,
    String description = '',
    required String cycleType,
    required double contributionAmount,
    required int cycleLength,
  }) async {
    if (userId == null) return;

    try {
      state = const AsyncValue.loading();
      final cycleTypeEnum = _parseCycleType(cycleType);

      await GroupManagementService.createGroup(
        adminId: userId!,
        name: name,
        description: description,
        cycleType: cycleTypeEnum,
        contributionAmount: contributionAmount,
        cycleLength: cycleLength,
      );

      await loadGroups();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  CycleType _parseCycleType(String type) {
    switch (type) {
      case 'weekly':
        return CycleType.weekly;
      case 'biweekly':
        return CycleType.biweekly;
      case 'monthly':
        return CycleType.monthly;
      default:
        return CycleType.monthly;
    }
  }
}

/// Group detail provider
final groupDetailProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, groupId) async {
      try {
        final groupDoc = await FirebaseService.firestore
            .collection('groups')
            .doc(groupId)
            .get();
        if (!groupDoc.exists) {
          return null;
        }

        final data = groupDoc.data()!;
        return {
          'id': groupDoc.id,
          'name': data['name'],
          'description': data['description'],
          'memberIds': data['memberIds'] ?? [],
          'contributionAmount': (data['contributionAmount'] ?? 0.0).toDouble(),
          'cycleType': data['cycleType'],
          'cycleLength': data['cycleLength'] ?? 0,
          'currentCycle': data['currentCycle'] ?? 0,
          'isActive': data['isActive'] ?? true,
          'adminId': data['adminId'],
        };
      } catch (e) {
        rethrow;
      }
    });
