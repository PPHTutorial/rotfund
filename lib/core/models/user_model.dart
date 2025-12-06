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
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final DateTime? emailVerifiedAt;
  final DateTime? phoneVerifiedAt;
  // Location data from IP geolocation
  final String? ipAddress;
  final bool? isEu;
  final String? city;
  final String? region;
  final String? regionCode;
  final String? regionType;
  final String? countryName;
  final String? countryCode;
  final String? continentName;
  final String? continentCode;
  final double? latitude;
  final double? longitude;
  final String? postal;
  final String? callingCode;
  final String? flag;
  final String? emojiFlag;
  final String? emojiUnicode;
  final List<Map<String, dynamic>>? languages;
  final Map<String, dynamic>? currency;
  final Map<String, dynamic>? timeZone;
  final Map<String, dynamic>?
  residence; // Detailed address from reverse geocoding
  final double? accuracyRadius; // Location accuracy radius in meters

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
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    this.ipAddress,
    this.isEu,
    this.city,
    this.region,
    this.regionCode,
    this.regionType,
    this.countryName,
    this.countryCode,
    this.continentName,
    this.continentCode,
    this.latitude,
    this.longitude,
    this.postal,
    this.callingCode,
    this.flag,
    this.emojiFlag,
    this.emojiUnicode,
    this.languages,
    this.currency,
    this.timeZone,
    this.residence,
    this.accuracyRadius,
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
      isEmailVerified: data['isEmailVerified'] ?? false,
      isPhoneVerified: data['isPhoneVerified'] ?? false,
      emailVerifiedAt: (data['emailVerifiedAt'] as Timestamp?)?.toDate(),
      phoneVerifiedAt: (data['phoneVerifiedAt'] as Timestamp?)?.toDate(),
      ipAddress: data['ipAddress'],
      isEu: data['isEu'] as bool?,
      city: data['city'],
      region: data['region'],
      regionCode: data['regionCode'],
      regionType: data['regionType'],
      countryName: data['countryName'],
      countryCode: data['countryCode'],
      continentName: data['continentName'],
      continentCode: data['continentCode'],
      latitude: data['latitude'] != null
          ? (data['latitude'] as num).toDouble()
          : null,
      longitude: data['longitude'] != null
          ? (data['longitude'] as num).toDouble()
          : null,
      postal: data['postal'],
      callingCode: data['callingCode'],
      flag: data['flag'],
      emojiFlag: data['emojiFlag'],
      emojiUnicode: data['emojiUnicode'],
      languages: data['languages'] != null
          ? List<Map<String, dynamic>>.from(data['languages'])
          : null,
      currency: data['currency'] as Map<String, dynamic>?,
      timeZone: data['timeZone'] as Map<String, dynamic>?,
      residence: data['residence'] as Map<String, dynamic>?,
      accuracyRadius: data['accuracyRadius'] != null
          ? (data['accuracyRadius'] as num).toDouble()
          : null,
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
      'isEmailVerified': isEmailVerified,
      'isPhoneVerified': isPhoneVerified,
      if (emailVerifiedAt != null)
        'emailVerifiedAt': Timestamp.fromDate(emailVerifiedAt!),
      if (phoneVerifiedAt != null)
        'phoneVerifiedAt': Timestamp.fromDate(phoneVerifiedAt!),
      if (ipAddress != null) 'ipAddress': ipAddress,
      if (isEu != null) 'isEu': isEu,
      if (city != null) 'city': city,
      if (region != null) 'region': region,
      if (regionCode != null) 'regionCode': regionCode,
      if (regionType != null) 'regionType': regionType,
      if (countryName != null) 'countryName': countryName,
      if (countryCode != null) 'countryCode': countryCode,
      if (continentName != null) 'continentName': continentName,
      if (continentCode != null) 'continentCode': continentCode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (postal != null) 'postal': postal,
      if (callingCode != null) 'callingCode': callingCode,
      if (flag != null) 'flag': flag,
      if (emojiFlag != null) 'emojiFlag': emojiFlag,
      if (emojiUnicode != null) 'emojiUnicode': emojiUnicode,
      if (languages != null) 'languages': languages,
      if (currency != null) 'currency': currency,
      if (timeZone != null) 'timeZone': timeZone,
      if (residence != null) 'residence': residence,
      if (accuracyRadius != null) 'accuracyRadius': accuracyRadius,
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
    bool? isEmailVerified,
    bool? isPhoneVerified,
    DateTime? emailVerifiedAt,
    DateTime? phoneVerifiedAt,
    String? ipAddress,
    bool? isEu,
    String? city,
    String? region,
    String? regionCode,
    String? regionType,
    String? countryName,
    String? countryCode,
    String? continentName,
    String? continentCode,
    double? latitude,
    double? longitude,
    String? postal,
    String? callingCode,
    String? flag,
    String? emojiFlag,
    String? emojiUnicode,
    List<Map<String, dynamic>>? languages,
    Map<String, dynamic>? currency,
    Map<String, dynamic>? timeZone,
    Map<String, dynamic>? residence,
    double? accuracyRadius,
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
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      ipAddress: ipAddress ?? this.ipAddress,
      isEu: isEu ?? this.isEu,
      city: city ?? this.city,
      region: region ?? this.region,
      regionCode: regionCode ?? this.regionCode,
      regionType: regionType ?? this.regionType,
      countryName: countryName ?? this.countryName,
      countryCode: countryCode ?? this.countryCode,
      continentName: continentName ?? this.continentName,
      continentCode: continentCode ?? this.continentCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      postal: postal ?? this.postal,
      callingCode: callingCode ?? this.callingCode,
      flag: flag ?? this.flag,
      emojiFlag: emojiFlag ?? this.emojiFlag,
      emojiUnicode: emojiUnicode ?? this.emojiUnicode,
      languages: languages ?? this.languages,
      currency: currency ?? this.currency,
      timeZone: timeZone ?? this.timeZone,
      residence: residence ?? this.residence,
      accuracyRadius: accuracyRadius ?? this.accuracyRadius,
    );
  }
}
