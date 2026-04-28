import 'package:equatable/equatable.dart';

enum TransactionType {
  deposit,
  withdrawal,
  transfer,
  interest,
  fee,
  refund,
  autoSave,
  goalSave,
  safelock,
  safeLockUnlock,
  investmentBuy,
  dividende,
  tontineContribution,
  tontineReceive,
}

enum TransactionStatus { pending, completed, failed, reversed }

enum PaymentMethod { orangeMoney, moovMoney, corisMoney, bankTransfer, internal }

class TransactionModel extends Equatable {
  final String id;
  final String accountId;
  final String reference;
  final TransactionType type;
  final double amount;
  final double fee;
  final double netAmount;
  final double balanceAfter;
  final String description;
  final TransactionStatus status;
  final PaymentMethod? paymentMethod;
  final String? externalReference;
  final String? relatedId;
  final DateTime? processedAt;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.accountId,
    required this.reference,
    required this.type,
    required this.amount,
    this.fee = 0,
    required this.netAmount,
    required this.balanceAfter,
    required this.description,
    required this.status,
    this.paymentMethod,
    this.externalReference,
    this.relatedId,
    this.processedAt,
    required this.createdAt,
  });

  bool get isCredit => [
        TransactionType.deposit,
        TransactionType.interest,
        TransactionType.refund,
        TransactionType.safeLockUnlock,
        TransactionType.dividende,
        TransactionType.tontineReceive,
      ].contains(type);

  bool get isDebit => !isCredit;

  String get typeLabel {
    switch (type) {
      case TransactionType.deposit:
        return 'Dépôt';
      case TransactionType.withdrawal:
        return 'Retrait';
      case TransactionType.transfer:
        return 'Transfert';
      case TransactionType.interest:
        return 'Intérêts';
      case TransactionType.fee:
        return 'Frais';
      case TransactionType.refund:
        return 'Remboursement';
      case TransactionType.autoSave:
        return 'Épargne Auto';
      case TransactionType.goalSave:
        return 'Objectif';
      case TransactionType.safelock:
        return 'SafeLock';
      case TransactionType.safeLockUnlock:
        return 'SafeLock Débloqué';
      case TransactionType.investmentBuy:
        return 'Investissement';
      case TransactionType.dividende:
        return 'Dividende';
      case TransactionType.tontineContribution:
        return 'Tontine';
      case TransactionType.tontineReceive:
        return 'Tontine Reçu';
    }
  }

  String get statusLabel {
    switch (status) {
      case TransactionStatus.pending:
        return 'En attente';
      case TransactionStatus.completed:
        return 'Réussi';
      case TransactionStatus.failed:
        return 'Échoué';
      case TransactionStatus.reversed:
        return 'Annulé';
    }
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) => TransactionModel(
        id: json['id'] as String,
        accountId: json['accountId'] as String,
        reference: json['reference'] as String,
        type: TransactionType.values.firstWhere(
            (e) => e.name == json['type'],
            orElse: () => TransactionType.deposit),
        amount: (json['amount'] as num).toDouble(),
        fee: (json['fee'] as num? ?? 0).toDouble(),
        netAmount: (json['netAmount'] as num).toDouble(),
        balanceAfter: (json['balanceAfter'] as num).toDouble(),
        description: json['description'] as String,
        status: TransactionStatus.values.firstWhere(
            (e) => e.name == json['status'],
            orElse: () => TransactionStatus.completed),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  @override
  List<Object?> get props => [id, reference, status];
}
