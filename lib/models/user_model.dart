import 'package:equatable/equatable.dart';

enum UserStatus { active, suspended, closed }
enum UserGender { male, female, other }
enum IdType { cni, passport, drivingLicense }
enum AppLanguage { fr, moore, dioula }

class UserModel extends Equatable {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final DateTime? dateOfBirth;
  final UserGender? gender;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isKycVerified;
  final IdType? idType;
  final String? idNumber;
  final String? profilePictureUrl;
  final AppLanguage language;
  final bool twoFactorEnabled;
  final UserStatus status;
  final String? referralCode;
  final String? referredBy;
  final DateTime? lastLoginAt;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.dateOfBirth,
    this.gender,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isKycVerified = false,
    this.idType,
    this.idNumber,
    this.profilePictureUrl,
    this.language = AppLanguage.fr,
    this.twoFactorEnabled = false,
    this.status = UserStatus.active,
    this.referralCode,
    this.referredBy,
    this.lastLoginAt,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  /// KYC status string for UI badges
  String get kycStatus => isKycVerified ? 'verified' : 'pending';

  /// Number of users referred (mock: always 3)
  int get referredCount => 3;

  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        dateOfBirth: json['dateOfBirth'] != null
            ? DateTime.parse(json['dateOfBirth'] as String)
            : null,
        isEmailVerified: json['isEmailVerified'] as bool? ?? false,
        isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
        isKycVerified: json['isKycVerified'] as bool? ?? false,
        profilePictureUrl: json['profilePictureUrl'] as String?,
        referralCode: json['referralCode'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
        'isKycVerified': isKycVerified,
        'profilePictureUrl': profilePictureUrl,
        'referralCode': referralCode,
        'createdAt': createdAt.toIso8601String(),
      };

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isKycVerified,
    String? profilePictureUrl,
    AppLanguage? language,
    bool? twoFactorEnabled,
    UserStatus? status,
  }) =>
      UserModel(
        id: id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        isEmailVerified: isEmailVerified ?? this.isEmailVerified,
        isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
        isKycVerified: isKycVerified ?? this.isKycVerified,
        idType: idType,
        idNumber: idNumber,
        profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
        language: language ?? this.language,
        twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
        status: status ?? this.status,
        referralCode: referralCode,
        referredBy: referredBy,
        lastLoginAt: lastLoginAt,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, email, phone, status];
}
