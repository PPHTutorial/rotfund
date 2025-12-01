import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType {
  deposit,
  withdrawal,
  contribution,
  payout,
  penalty,
  loan_disbursement,
  loan_repayment,
  penalty_refund,
  transfer,
}

enum TransactionStatus { pending, processing, completed, failed, cancelled }

class WalletTransactionModel {
  final String id;
  final String userId;
  final String? groupId;
  final TransactionType type;
  final TransactionStatus status;
  final double amount;
  final double balanceBefore;
  final double balanceAfter;
  final String? transactionId; // Flutterwave transaction ID
  final String? reference;
  final String? description;
  final String? momoNumber;
  final String? momoProvider;
  final DateTime? processedAt;
  final DateTime? completedAt;
  final String? failureReason;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  WalletTransactionModel({
    required this.id,
    required this.userId,
    this.groupId,
    required this.type,
    this.status = TransactionStatus.pending,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    this.transactionId,
    this.reference,
    this.description,
    this.momoNumber,
    this.momoProvider,
    this.processedAt,
    this.completedAt,
    this.failureReason,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory WalletTransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WalletTransactionModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      groupId: data['groupId'],
      type: _parseType(data['type'] ?? 'deposit'),
      status: _parseStatus(data['status'] ?? 'pending'),
      amount: (data['amount'] ?? 0.0).toDouble(),
      balanceBefore: (data['balanceBefore'] ?? 0.0).toDouble(),
      balanceAfter: (data['balanceAfter'] ?? 0.0).toDouble(),
      transactionId: data['transactionId'],
      reference: data['reference'],
      description: data['description'],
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

  static TransactionType _parseType(String type) {
    switch (type.toLowerCase()) {
      case 'withdrawal':
        return TransactionType.withdrawal;
      case 'contribution':
        return TransactionType.contribution;
      case 'payout':
        return TransactionType.payout;
      case 'penalty':
        return TransactionType.penalty;
      case 'loan_disbursement':
        return TransactionType.loan_disbursement;
      case 'loan_repayment':
        return TransactionType.loan_repayment;
      case 'penalty_refund':
        return TransactionType.penalty_refund;
      case 'transfer':
        return TransactionType.transfer;
      default:
        return TransactionType.deposit;
    }
  }

  static TransactionStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'processing':
        return TransactionStatus.processing;
      case 'completed':
        return TransactionStatus.completed;
      case 'failed':
        return TransactionStatus.failed;
      case 'cancelled':
        return TransactionStatus.cancelled;
      default:
        return TransactionStatus.pending;
    }
  }

  String get typeString {
    switch (type) {
      case TransactionType.deposit:
        return 'deposit';
      case TransactionType.withdrawal:
        return 'withdrawal';
      case TransactionType.contribution:
        return 'contribution';
      case TransactionType.payout:
        return 'payout';
      case TransactionType.penalty:
        return 'penalty';
      case TransactionType.loan_disbursement:
        return 'loan_disbursement';
      case TransactionType.loan_repayment:
        return 'loan_repayment';
      case TransactionType.penalty_refund:
        return 'penalty_refund';
      case TransactionType.transfer:
        return 'transfer';
    }
  }

  String get statusString {
    switch (status) {
      case TransactionStatus.pending:
        return 'pending';
      case TransactionStatus.processing:
        return 'processing';
      case TransactionStatus.completed:
        return 'completed';
      case TransactionStatus.failed:
        return 'failed';
      case TransactionStatus.cancelled:
        return 'cancelled';
    }
  }

  bool get isCredit => [
    TransactionType.deposit,
    TransactionType.payout,
    TransactionType.penalty_refund,
    TransactionType.transfer,
  ].contains(type);

  bool get isDebit => [
    TransactionType.withdrawal,
    TransactionType.contribution,
    TransactionType.penalty,
    TransactionType.loan_disbursement,
    TransactionType.loan_repayment,
  ].contains(type);

  bool get isCompleted => status == TransactionStatus.completed;

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      if (groupId != null) 'groupId': groupId,
      'type': typeString,
      'status': statusString,
      'amount': amount,
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      if (transactionId != null) 'transactionId': transactionId,
      if (reference != null) 'reference': reference,
      if (description != null) 'description': description,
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
