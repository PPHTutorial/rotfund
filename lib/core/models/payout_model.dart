import 'package:cloud_firestore/cloud_firestore.dart';

enum PayoutStatus { pending, processing, completed, failed, cancelled }

class PayoutModel {
  final String id;
  final String userId;
  final String groupId;
  final String cycleId;
  final double amount;
  final PayoutStatus status;
  final String? transactionId; // Flutterwave payout transaction ID
  final String? momoNumber;
  final String? momoProvider;
  final DateTime? processedAt;
  final DateTime? completedAt;
  final String? failureReason;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  PayoutModel({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.cycleId,
    required this.amount,
    this.status = PayoutStatus.pending,
    this.transactionId,
    this.momoNumber,
    this.momoProvider,
    this.processedAt,
    this.completedAt,
    this.failureReason,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory PayoutModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PayoutModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      groupId: data['groupId'] ?? '',
      cycleId: data['cycleId'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      status: _parseStatus(data['status'] ?? 'pending'),
      transactionId: data['transactionId'],
      momoNumber: data['momoNumber'],
      momoProvider: data['momoProvider'],
      processedAt: (data['processedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      failureReason: data['failureReason'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      metadata: data['metadata'],
    );
  }

  static PayoutStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'processing':
        return PayoutStatus.processing;
      case 'completed':
        return PayoutStatus.completed;
      case 'failed':
        return PayoutStatus.failed;
      case 'cancelled':
        return PayoutStatus.cancelled;
      default:
        return PayoutStatus.pending;
    }
  }

  String get statusString {
    switch (status) {
      case PayoutStatus.pending:
        return 'pending';
      case PayoutStatus.processing:
        return 'processing';
      case PayoutStatus.completed:
        return 'completed';
      case PayoutStatus.failed:
        return 'failed';
      case PayoutStatus.cancelled:
        return 'cancelled';
    }
  }

  bool get isCompleted => status == PayoutStatus.completed;
  bool get isFailed => status == PayoutStatus.failed;

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'groupId': groupId,
      'cycleId': cycleId,
      'amount': amount,
      'status': statusString,
      if (transactionId != null) 'transactionId': transactionId,
      if (momoNumber != null) 'momoNumber': momoNumber,
      if (momoProvider != null) 'momoProvider': momoProvider,
      if (processedAt != null) 'processedAt': Timestamp.fromDate(processedAt!),
      if (completedAt != null) 'completedAt': Timestamp.fromDate(completedAt!),
      if (failureReason != null) 'failureReason': failureReason,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (metadata != null) 'metadata': metadata,
    };
  }
}
