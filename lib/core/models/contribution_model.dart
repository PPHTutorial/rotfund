import 'package:cloud_firestore/cloud_firestore.dart';

enum ContributionStatus { pending, paid, late, defaulted, refunded }

enum PaymentMethod { momo, card, bank_transfer }

class ContributionModel {
  final String id;
  final String userId;
  final String groupId;
  final String cycleId;
  final double amount;
  final ContributionStatus status;
  final PaymentMethod? paymentMethod;
  final String? transactionId; // Flutterwave transaction ID
  final String? momoNumber;
  final DateTime? paidAt;
  final DateTime? deadline;
  final bool isLate;
  final double? lateFee;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  ContributionModel({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.cycleId,
    required this.amount,
    this.status = ContributionStatus.pending,
    this.paymentMethod,
    this.transactionId,
    this.momoNumber,
    this.paidAt,
    this.deadline,
    this.isLate = false,
    this.lateFee,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory ContributionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContributionModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      groupId: data['groupId'] ?? '',
      cycleId: data['cycleId'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      status: _parseStatus(data['status'] ?? 'pending'),
      paymentMethod: data['paymentMethod'] != null
          ? _parsePaymentMethod(data['paymentMethod'])
          : null,
      transactionId: data['transactionId'],
      momoNumber: data['momoNumber'],
      paidAt: (data['paidAt'] as Timestamp?)?.toDate(),
      deadline: (data['deadline'] as Timestamp?)?.toDate(),
      isLate: data['isLate'] ?? false,
      lateFee: data['lateFee'] != null
          ? (data['lateFee'] as num).toDouble()
          : null,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      metadata: data['metadata'],
    );
  }

  static ContributionStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return ContributionStatus.paid;
      case 'late':
        return ContributionStatus.late;
      case 'defaulted':
        return ContributionStatus.defaulted;
      case 'refunded':
        return ContributionStatus.refunded;
      default:
        return ContributionStatus.pending;
    }
  }

  static PaymentMethod _parsePaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'momo':
        return PaymentMethod.momo;
      case 'card':
        return PaymentMethod.card;
      case 'bank_transfer':
        return PaymentMethod.bank_transfer;
      default:
        return PaymentMethod.momo;
    }
  }

  String get statusString {
    switch (status) {
      case ContributionStatus.pending:
        return 'pending';
      case ContributionStatus.paid:
        return 'paid';
      case ContributionStatus.late:
        return 'late';
      case ContributionStatus.defaulted:
        return 'defaulted';
      case ContributionStatus.refunded:
        return 'refunded';
    }
  }

  String? get paymentMethodString {
    switch (paymentMethod) {
      case PaymentMethod.momo:
        return 'momo';
      case PaymentMethod.card:
        return 'card';
      case PaymentMethod.bank_transfer:
        return 'bank_transfer';
      default:
        return null;
    }
  }

  bool get isPaid => status == ContributionStatus.paid;
  bool get isOverdue =>
      deadline != null && DateTime.now().isAfter(deadline!) && !isPaid;

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'groupId': groupId,
      'cycleId': cycleId,
      'amount': amount,
      'status': statusString,
      if (paymentMethod != null) 'paymentMethod': paymentMethodString,
      if (transactionId != null) 'transactionId': transactionId,
      if (momoNumber != null) 'momoNumber': momoNumber,
      if (paidAt != null) 'paidAt': Timestamp.fromDate(paidAt!),
      if (deadline != null) 'deadline': Timestamp.fromDate(deadline!),
      'isLate': isLate,
      if (lateFee != null) 'lateFee': lateFee,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (metadata != null) 'metadata': metadata,
    };
  }
}
