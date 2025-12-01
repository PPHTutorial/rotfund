import 'package:cloud_firestore/cloud_firestore.dart';

enum CycleStatus { pending, active, completed, cancelled }

class CycleModel {
  final String id;
  final String groupId;
  final int cycleNumber; // 1, 2, 3, etc.
  final CycleStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? paymentDeadline;
  final String? payoutUserId; // Who receives payout this cycle
  final double totalContributions;
  final double totalPayout;
  final int totalMembers;
  final int paidMembers;
  final int defaultedMembers;
  final DateTime? payoutDate;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  CycleModel({
    required this.id,
    required this.groupId,
    required this.cycleNumber,
    this.status = CycleStatus.pending,
    required this.startDate,
    required this.endDate,
    this.paymentDeadline,
    this.payoutUserId,
    this.totalContributions = 0.0,
    this.totalPayout = 0.0,
    this.totalMembers = 0,
    this.paidMembers = 0,
    this.defaultedMembers = 0,
    this.payoutDate,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory CycleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CycleModel(
      id: doc.id,
      groupId: data['groupId'] ?? '',
      cycleNumber: data['cycleNumber'] ?? 0,
      status: _parseStatus(data['status'] ?? 'pending'),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      paymentDeadline: (data['paymentDeadline'] as Timestamp?)?.toDate(),
      payoutUserId: data['payoutUserId'],
      totalContributions: (data['totalContributions'] ?? 0.0).toDouble(),
      totalPayout: (data['totalPayout'] ?? 0.0).toDouble(),
      totalMembers: data['totalMembers'] ?? 0,
      paidMembers: data['paidMembers'] ?? 0,
      defaultedMembers: data['defaultedMembers'] ?? 0,
      payoutDate: (data['payoutDate'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      metadata: data['metadata'],
    );
  }

  static CycleStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return CycleStatus.active;
      case 'completed':
        return CycleStatus.completed;
      case 'cancelled':
        return CycleStatus.cancelled;
      default:
        return CycleStatus.pending;
    }
  }

  String get statusString {
    switch (status) {
      case CycleStatus.pending:
        return 'pending';
      case CycleStatus.active:
        return 'active';
      case CycleStatus.completed:
        return 'completed';
      case CycleStatus.cancelled:
        return 'cancelled';
    }
  }

  bool get isActive => status == CycleStatus.active;
  bool get isCompleted => status == CycleStatus.completed;
  bool get isOverdue => DateTime.now().isAfter(endDate) && !isCompleted;

  Map<String, dynamic> toFirestore() {
    return {
      'groupId': groupId,
      'cycleNumber': cycleNumber,
      'status': statusString,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      if (paymentDeadline != null)
        'paymentDeadline': Timestamp.fromDate(paymentDeadline!),
      if (payoutUserId != null) 'payoutUserId': payoutUserId,
      'totalContributions': totalContributions,
      'totalPayout': totalPayout,
      'totalMembers': totalMembers,
      'paidMembers': paidMembers,
      'defaultedMembers': defaultedMembers,
      if (payoutDate != null) 'payoutDate': Timestamp.fromDate(payoutDate!),
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (metadata != null) 'metadata': metadata,
    };
  }
}
