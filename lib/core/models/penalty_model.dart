import 'package:cloud_firestore/cloud_firestore.dart';

enum PenaltyStatus { pending, applied, distributed, refunded }

class PenaltyModel {
  final String id;
  final String userId;
  final String groupId;
  final String cycleId;
  final String contributionId;
  final String reason; // late_payment, default, etc.
  final double amount;
  final double groupShare; // 70% of penalty
  final double appShare; // 30% of penalty
  final PenaltyStatus status;
  final DateTime? appliedAt;
  final DateTime? distributedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  PenaltyModel({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.cycleId,
    required this.contributionId,
    required this.reason,
    required this.amount,
    this.groupShare = 0.0,
    this.appShare = 0.0,
    this.status = PenaltyStatus.pending,
    this.appliedAt,
    this.distributedAt,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory PenaltyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PenaltyModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      groupId: data['groupId'] ?? '',
      cycleId: data['cycleId'] ?? '',
      contributionId: data['contributionId'] ?? '',
      reason: data['reason'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      groupShare: (data['groupShare'] ?? 0.0).toDouble(),
      appShare: (data['appShare'] ?? 0.0).toDouble(),
      status: _parseStatus(data['status'] ?? 'pending'),
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate(),
      distributedAt: (data['distributedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      metadata: data['metadata'],
    );
  }

  static PenaltyStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'applied':
        return PenaltyStatus.applied;
      case 'distributed':
        return PenaltyStatus.distributed;
      case 'refunded':
        return PenaltyStatus.refunded;
      default:
        return PenaltyStatus.pending;
    }
  }

  String get statusString {
    switch (status) {
      case PenaltyStatus.pending:
        return 'pending';
      case PenaltyStatus.applied:
        return 'applied';
      case PenaltyStatus.distributed:
        return 'distributed';
      case PenaltyStatus.refunded:
        return 'refunded';
    }
  }

  bool get isDistributed => status == PenaltyStatus.distributed;

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'groupId': groupId,
      'cycleId': cycleId,
      'contributionId': contributionId,
      'reason': reason,
      'amount': amount,
      'groupShare': groupShare,
      'appShare': appShare,
      'status': statusString,
      if (appliedAt != null) 'appliedAt': Timestamp.fromDate(appliedAt!),
      if (distributedAt != null)
        'distributedAt': Timestamp.fromDate(distributedAt!),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (metadata != null) 'metadata': metadata,
    };
  }
}
