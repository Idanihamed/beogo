import 'package:equatable/equatable.dart';

enum BankAccountStatus { active, pending, suspended }

class BankAccountModel extends Equatable {
  final String id;
  final String userId;
  final String bankId;
  final String bankName;
  final String bankLogo; // emoji
  final String bankColor; // hex
  final String accountNumber;
  final String accountHolderName;
  final String? rib; // RIB/BBAN format BCEAO
  final bool isVerified;
  final bool isDefault;
  final BankAccountStatus status;
  final DateTime createdAt;

  const BankAccountModel({
    required this.id,
    required this.userId,
    required this.bankId,
    required this.bankName,
    required this.bankLogo,
    required this.bankColor,
    required this.accountNumber,
    required this.accountHolderName,
    this.rib,
    this.isVerified = false,
    this.isDefault = false,
    this.status = BankAccountStatus.pending,
    required this.createdAt,
  });

  // ── Computed ───────────────────────────────────────────────

  bool get isActive => status == BankAccountStatus.active;
  bool get isPending => status == BankAccountStatus.pending;

  String get statusLabel {
    switch (status) {
      case BankAccountStatus.active:
        return 'Actif';
      case BankAccountStatus.pending:
        return 'En vérification';
      case BankAccountStatus.suspended:
        return 'Suspendu';
    }
  }

  String get maskedAccountNumber {
    if (accountNumber.length <= 4) return accountNumber;
    final last4 = accountNumber.substring(accountNumber.length - 4);
    return '•••• •••• $last4';
  }

  // ── JSON ───────────────────────────────────────────────────

  factory BankAccountModel.fromJson(Map<String, dynamic> json) =>
      BankAccountModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        bankId: '', // not in current schema
        bankName: json['bankName'] as String,
        bankLogo: json['bankLogo'] as String? ?? '🏦',
        bankColor: '#003087', // default
        accountNumber: json['accountNumber'] as String,
        accountHolderName: json['accountName'] as String,
        rib: json['accountNumber'] as String?,
        isVerified: json['isVerified'] as bool? ?? false,
        isDefault: json['isDefault'] as bool? ?? false,
        status: BankAccountStatus.active,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'bank_id': bankId,
        'bank_name': bankName,
        'bank_logo': bankLogo,
        'bank_color': bankColor,
        'account_number': accountNumber,
        'account_holder_name': accountHolderName,
        'rib': rib,
        'is_verified': isVerified,
        'is_default': isDefault,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
      };

  BankAccountModel copyWith({
    String? accountHolderName,
    String? rib,
    bool? isVerified,
    bool? isDefault,
    BankAccountStatus? status,
  }) =>
      BankAccountModel(
        id: id,
        userId: userId,
        bankId: bankId,
        bankName: bankName,
        bankLogo: bankLogo,
        bankColor: bankColor,
        accountNumber: accountNumber,
        accountHolderName: accountHolderName ?? this.accountHolderName,
        rib: rib ?? this.rib,
        isVerified: isVerified ?? this.isVerified,
        isDefault: isDefault ?? this.isDefault,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, accountNumber, status, isDefault];
}
