import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String? email;
  final String? phoneNumber;
  final String? fullName;
  final String? profilePictureUrl;
  final String? momoNumber;
  final String? momoProvider; // MTN, Vodafone, AirtelTigo
  final String kycStatus; // pending, approved, rejected
  final double trustScore; // 0-100
  final double balance; // Wallet balance
  final int contributionStreak; // Days of consistent contributions
  final bool hasDefaultHistory;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginAt;
  final String? fcmToken;
  final bool isActive;
  final Map<String, dynamic>? metadata;

  UserModel({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.fullName,
    this.profilePictureUrl,
    this.momoNumber,
    this.momoProvider,
    this.kycStatus = 'pending',
    this.trustScore = 50.0,
    this.balance = 0.0,
    this.contributionStreak = 0,
    this.hasDefaultHistory = false,
    this.createdAt,
    this.updatedAt,
    this.lastLoginAt,
    this.fcmToken,
    this.isActive = true,
    this.metadata,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'],
      phoneNumber: data['phoneNumber'],
      fullName: data['fullName'],
      profilePictureUrl: data['profilePictureUrl'],
      momoNumber: data['momoNumber'],
      momoProvider: data['momoProvider'],
      kycStatus: data['kycStatus'] ?? 'pending',
      trustScore: (data['trustScore'] ?? 50.0).toDouble(),
      balance: (data['balance'] ?? 0.0).toDouble(),
      contributionStreak: data['contributionStreak'] ?? 0,
      hasDefaultHistory: data['hasDefaultHistory'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      fcmToken: data['fcmToken'],
      isActive: data['isActive'] ?? true,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (fullName != null) 'fullName': fullName,
      if (profilePictureUrl != null) 'profilePictureUrl': profilePictureUrl,
      if (momoNumber != null) 'momoNumber': momoNumber,
      if (momoProvider != null) 'momoProvider': momoProvider,
      'kycStatus': kycStatus,
      'trustScore': trustScore,
      'balance': balance,
      'contributionStreak': contributionStreak,
      'hasDefaultHistory': hasDefaultHistory,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      if (lastLoginAt != null) 'lastLoginAt': Timestamp.fromDate(lastLoginAt!),
      if (fcmToken != null) 'fcmToken': fcmToken,
      'isActive': isActive,
      if (metadata != null) 'metadata': metadata,
    };
  }

  UserModel copyWith({
    String? email,
    String? phoneNumber,
    String? fullName,
    String? profilePictureUrl,
    String? momoNumber,
    String? momoProvider,
    String? kycStatus,
    double? trustScore,
    double? balance,
    int? contributionStreak,
    bool? hasDefaultHistory,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
    String? fcmToken,
    bool? isActive,
    Map<String, dynamic>? metadata,
  }) {
    return UserModel(
      uid: uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fullName: fullName ?? this.fullName,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      momoNumber: momoNumber ?? this.momoNumber,
      momoProvider: momoProvider ?? this.momoProvider,
      kycStatus: kycStatus ?? this.kycStatus,
      trustScore: trustScore ?? this.trustScore,
      balance: balance ?? this.balance,
      contributionStreak: contributionStreak ?? this.contributionStreak,
      hasDefaultHistory: hasDefaultHistory ?? this.hasDefaultHistory,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      fcmToken: fcmToken ?? this.fcmToken,
      isActive: isActive ?? this.isActive,
      metadata: metadata ?? this.metadata,
    );
  }
}
