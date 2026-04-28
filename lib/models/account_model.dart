import 'package:equatable/equatable.dart';

enum AccountType { savings, investment }
enum AccountStatus { active, suspended, closed }

class AccountModel extends Equatable {
  final String id;
  final String userId;
  final String accountNumber;
  final AccountType accountType;
  final double balance;
  final double availableBalance;
  final double lockedBalance;
  final double totalInterestEarned;
  final String currency;
  final AccountStatus status;
  final DateTime? lastTransactionAt;
  final DateTime createdAt;

  const AccountModel({
    required this.id,
    required this.userId,
    required this.accountNumber,
    required this.accountType,
    required this.balance,
    required this.availableBalance,
    required this.lockedBalance,
    this.totalInterestEarned = 0,
    this.currency = 'XOF',
    this.status = AccountStatus.active,
    this.lastTransactionAt,
    required this.createdAt,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) => AccountModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        accountNumber: json['accountNumber'] as String,
        accountType: AccountType.values.firstWhere(
            (e) => e.name == (json['accountType'] ?? 'savings'),
            orElse: () => AccountType.savings),
        balance: (json['totalBalance'] as num? ?? 0).toDouble(),
        availableBalance: (json['availableBalance'] as num? ?? 0).toDouble(),
        lockedBalance: (json['lockedBalance'] as num? ?? 0).toDouble(),
        totalInterestEarned: (json['totalInterestEarned'] as num? ?? 0).toDouble(),
        currency: json['currency'] as String? ?? 'XOF',
        status: AccountStatus.values.firstWhere(
            (e) => e.name == (json['status'] ?? 'active'),
            orElse: () => AccountStatus.active),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'accountNumber': accountNumber,
        'accountType': accountType.name,
        'totalBalance': balance,
        'availableBalance': availableBalance,
        'lockedBalance': lockedBalance,
        'totalInterestEarned': totalInterestEarned,
        'currency': currency,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, accountNumber, balance];
}
