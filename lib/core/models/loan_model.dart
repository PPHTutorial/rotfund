import 'package:cloud_firestore/cloud_firestore.dart';

enum LoanStatus { pending, approved, rejected, active, repaid, defaulted }

enum LoanRepaymentMethod { auto_deduction, manual }

class LoanModel {
  final String id;
  final String userId;
  final String groupId;
  final String cycleId; // Cycle they're requesting early payout for
  final double requestedAmount;
  final double approvedAmount;
  final double interestRate; // Percentage (5-15%)
  final double convenienceFee; // Percentage
  final double totalAmount; // approvedAmount + interest + fee
  final LoanStatus status;
  final double? trustScoreAtRequest; // User's trust score when requested
  final bool requiresGroupGuarantee;
  final List<String>? guarantorIds;
  final LoanRepaymentMethod repaymentMethod;
  final double amountRepaid;
  final double remainingAmount;
  final DateTime? approvedAt;
  final DateTime? disbursedAt;
  final DateTime? dueDate;
  final DateTime? repaidAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? rejectionReason;
  final Map<String, dynamic>? metadata;

  LoanModel({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.cycleId,
    required this.requestedAmount,
    this.approvedAmount = 0.0,
    this.interestRate = 10.0,
    this.convenienceFee = 5.0,
    this.totalAmount = 0.0,
    this.status = LoanStatus.pending,
    this.trustScoreAtRequest,
    this.requiresGroupGuarantee = false,
    this.guarantorIds,
    this.repaymentMethod = LoanRepaymentMethod.auto_deduction,
    this.amountRepaid = 0.0,
    this.remainingAmount = 0.0,
    this.approvedAt,
    this.disbursedAt,
    this.dueDate,
    this.repaidAt,
    this.createdAt,
    this.updatedAt,
    this.rejectionReason,
    this.metadata,
  });

  factory LoanModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LoanModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      groupId: data['groupId'] ?? '',
      cycleId: data['cycleId'] ?? '',
      requestedAmount: (data['requestedAmount'] ?? 0.0).toDouble(),
      approvedAmount: (data['approvedAmount'] ?? 0.0).toDouble(),
      interestRate: (data['interestRate'] ?? 10.0).toDouble(),
      convenienceFee: (data['convenienceFee'] ?? 5.0).toDouble(),
      totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
      status: _parseStatus(data['status'] ?? 'pending'),
      trustScoreAtRequest: data['trustScoreAtRequest'] != null
          ? (data['trustScoreAtRequest'] as num).toDouble()
          : null,
      requiresGroupGuarantee: data['requiresGroupGuarantee'] ?? false,
      guarantorIds: data['guarantorIds'] != null
          ? List<String>.from(data['guarantorIds'])
          : null,
      repaymentMethod: _parseRepaymentMethod(
        data['repaymentMethod'] ?? 'auto_deduction',
      ),
      amountRepaid: (data['amountRepaid'] ?? 0.0).toDouble(),
      remainingAmount: (data['remainingAmount'] ?? 0.0).toDouble(),
      approvedAt: (data['approvedAt'] as Timestamp?)?.toDate(),
      disbursedAt: (data['disbursedAt'] as Timestamp?)?.toDate(),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      repaidAt: (data['repaidAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      rejectionReason: data['rejectionReason'],
      metadata: data['metadata'],
    );
  }

  static LoanStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return LoanStatus.approved;
      case 'rejected':
        return LoanStatus.rejected;
      case 'active':
        return LoanStatus.active;
      case 'repaid':
        return LoanStatus.repaid;
      case 'defaulted':
        return LoanStatus.defaulted;
      default:
        return LoanStatus.pending;
    }
  }

  static LoanRepaymentMethod _parseRepaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'manual':
        return LoanRepaymentMethod.manual;
      default:
        return LoanRepaymentMethod.auto_deduction;
    }
  }

  String get statusString {
    switch (status) {
      case LoanStatus.pending:
        return 'pending';
      case LoanStatus.approved:
        return 'approved';
      case LoanStatus.rejected:
        return 'rejected';
      case LoanStatus.active:
        return 'active';
      case LoanStatus.repaid:
        return 'repaid';
      case LoanStatus.defaulted:
        return 'defaulted';
    }
  }

  String get repaymentMethodString {
    switch (repaymentMethod) {
      case LoanRepaymentMethod.auto_deduction:
        return 'auto_deduction';
      case LoanRepaymentMethod.manual:
        return 'manual';
    }
  }

  bool get isApproved => status == LoanStatus.approved;
  bool get isActive => status == LoanStatus.active;
  bool get isRepaid => status == LoanStatus.repaid;
  bool get isOverdue =>
      dueDate != null && DateTime.now().isAfter(dueDate!) && !isRepaid;

  double calculateTotalAmount() {
    final interest = approvedAmount * (interestRate / 100);
    final fee = approvedAmount * (convenienceFee / 100);
    return approvedAmount + interest + fee;
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'groupId': groupId,
      'cycleId': cycleId,
      'requestedAmount': requestedAmount,
      'approvedAmount': approvedAmount,
      'interestRate': interestRate,
      'convenienceFee': convenienceFee,
      'totalAmount': totalAmount,
      'status': statusString,
      if (trustScoreAtRequest != null)
        'trustScoreAtRequest': trustScoreAtRequest,
      'requiresGroupGuarantee': requiresGroupGuarantee,
      if (guarantorIds != null) 'guarantorIds': guarantorIds,
      'repaymentMethod': repaymentMethodString,
      'amountRepaid': amountRepaid,
      'remainingAmount': remainingAmount,
      if (approvedAt != null) 'approvedAt': Timestamp.fromDate(approvedAt!),
      if (disbursedAt != null) 'disbursedAt': Timestamp.fromDate(disbursedAt!),
      if (dueDate != null) 'dueDate': Timestamp.fromDate(dueDate!),
      if (repaidAt != null) 'repaidAt': Timestamp.fromDate(repaidAt!),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
      if (metadata != null) 'metadata': metadata,
    };
  }
}
