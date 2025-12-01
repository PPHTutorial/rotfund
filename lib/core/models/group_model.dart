import 'package:cloud_firestore/cloud_firestore.dart';

enum CycleType { weekly, biweekly, monthly }

class GroupModel {
  final String id;
  final String name;
  final String description;
  final String adminId;
  final List<String> adminIds; // Multiple admins support
  final CycleType cycleType;
  final double contributionAmount;
  final int cycleLength; // Number of cycles
  final int currentCycle; // Current cycle number (1-based)
  final List<String> memberIds;
  final Map<String, dynamic> rules; // Penalties, deadlines, payout order
  final String? inviteLink;
  final bool requiresApproval; // Join requires admin approval
  final double groupBalance; // Total group wallet balance
  final DateTime? cycleStartDate;
  final DateTime? cycleEndDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final String? payoutOrder; // JSON string of user IDs in payout order

  GroupModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.adminId,
    this.adminIds = const [],
    required this.cycleType,
    required this.contributionAmount,
    required this.cycleLength,
    this.currentCycle = 1,
    this.memberIds = const [],
    this.rules = const {},
    this.inviteLink,
    this.requiresApproval = true,
    this.groupBalance = 0.0,
    this.cycleStartDate,
    this.cycleEndDate,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.payoutOrder,
  });

  factory GroupModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GroupModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      adminId: data['adminId'] ?? '',
      adminIds: List<String>.from(data['adminIds'] ?? []),
      cycleType: _parseCycleType(data['cycleType'] ?? 'weekly'),
      contributionAmount: (data['contributionAmount'] ?? 0.0).toDouble(),
      cycleLength: data['cycleLength'] ?? 10,
      currentCycle: data['currentCycle'] ?? 1,
      memberIds: List<String>.from(data['memberIds'] ?? []),
      rules: Map<String, dynamic>.from(data['rules'] ?? {}),
      inviteLink: data['inviteLink'],
      requiresApproval: data['requiresApproval'] ?? true,
      groupBalance: (data['groupBalance'] ?? 0.0).toDouble(),
      cycleStartDate: (data['cycleStartDate'] as Timestamp?)?.toDate(),
      cycleEndDate: (data['cycleEndDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      isActive: data['isActive'] ?? true,
      payoutOrder: data['payoutOrder'],
    );
  }

  static CycleType _parseCycleType(String type) {
    switch (type.toLowerCase()) {
      case 'weekly':
        return CycleType.weekly;
      case 'biweekly':
        return CycleType.biweekly;
      case 'monthly':
        return CycleType.monthly;
      default:
        return CycleType.weekly;
    }
  }

  String get cycleTypeString {
    switch (cycleType) {
      case CycleType.weekly:
        return 'weekly';
      case CycleType.biweekly:
        return 'biweekly';
      case CycleType.monthly:
        return 'monthly';
    }
  }

  int get daysPerCycle {
    switch (cycleType) {
      case CycleType.weekly:
        return 7;
      case CycleType.biweekly:
        return 14;
      case CycleType.monthly:
        return 30;
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'adminId': adminId,
      'adminIds': adminIds,
      'cycleType': cycleTypeString,
      'contributionAmount': contributionAmount,
      'cycleLength': cycleLength,
      'currentCycle': currentCycle,
      'memberIds': memberIds,
      'rules': rules,
      if (inviteLink != null) 'inviteLink': inviteLink,
      'requiresApproval': requiresApproval,
      'groupBalance': groupBalance,
      if (cycleStartDate != null)
        'cycleStartDate': Timestamp.fromDate(cycleStartDate!),
      if (cycleEndDate != null)
        'cycleEndDate': Timestamp.fromDate(cycleEndDate!),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      'isActive': isActive,
      if (payoutOrder != null) 'payoutOrder': payoutOrder,
    };
  }

  GroupModel copyWith({
    String? name,
    String? description,
    String? adminId,
    List<String>? adminIds,
    CycleType? cycleType,
    double? contributionAmount,
    int? cycleLength,
    int? currentCycle,
    List<String>? memberIds,
    Map<String, dynamic>? rules,
    String? inviteLink,
    bool? requiresApproval,
    double? groupBalance,
    DateTime? cycleStartDate,
    DateTime? cycleEndDate,
    DateTime? updatedAt,
    bool? isActive,
    String? payoutOrder,
  }) {
    return GroupModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      adminId: adminId ?? this.adminId,
      adminIds: adminIds ?? this.adminIds,
      cycleType: cycleType ?? this.cycleType,
      contributionAmount: contributionAmount ?? this.contributionAmount,
      cycleLength: cycleLength ?? this.cycleLength,
      currentCycle: currentCycle ?? this.currentCycle,
      memberIds: memberIds ?? this.memberIds,
      rules: rules ?? this.rules,
      inviteLink: inviteLink ?? this.inviteLink,
      requiresApproval: requiresApproval ?? this.requiresApproval,
      groupBalance: groupBalance ?? this.groupBalance,
      cycleStartDate: cycleStartDate ?? this.cycleStartDate,
      cycleEndDate: cycleEndDate ?? this.cycleEndDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      payoutOrder: payoutOrder ?? this.payoutOrder,
    );
  }
}
