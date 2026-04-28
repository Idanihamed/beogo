import 'package:equatable/equatable.dart';

enum CardType { virtual, physical }

enum CardNetwork { visa, mastercard }

enum CardStatus { active, blocked, expired, pending }

class BankCardModel extends Equatable {
  final String id;
  final String userId;
  final String maskedNumber; // e.g. "**** **** **** 4242"
  final String last4;
  final String holderName;
  final int expiryMonth;
  final int expiryYear;
  final CardType cardType;
  final CardNetwork network;
  final CardStatus status;
  final double spendingLimit;
  final double spentThisMonth;
  final bool isDefault;
  final String? color; // hex string for card gradient, optional
  final DateTime createdAt;

  const BankCardModel({
    required this.id,
    required this.userId,
    required this.maskedNumber,
    required this.last4,
    required this.holderName,
    required this.expiryMonth,
    required this.expiryYear,
    required this.cardType,
    required this.network,
    required this.status,
    required this.spendingLimit,
    required this.spentThisMonth,
    required this.isDefault,
    this.color,
    required this.createdAt,
  });

  // ── Computed ───────────────────────────────────────────────

  bool get isActive => status == CardStatus.active;
  bool get isBlocked => status == CardStatus.blocked;
  bool get isExpired => status == CardStatus.expired;

  String get statusLabel {
    switch (status) {
      case CardStatus.active:
        return 'Active';
      case CardStatus.blocked:
        return 'Bloquée';
      case CardStatus.expired:
        return 'Expirée';
      case CardStatus.pending:
        return 'En cours';
    }
  }

  String get typeLabel {
    switch (cardType) {
      case CardType.virtual:
        return 'Virtuelle';
      case CardType.physical:
        return 'Physique';
    }
  }

  String get networkLabel {
    switch (network) {
      case CardNetwork.visa:
        return 'Visa';
      case CardNetwork.mastercard:
        return 'Mastercard';
    }
  }

  String get expiryFormatted {
    final m = expiryMonth.toString().padLeft(2, '0');
    final y = expiryYear.toString().substring(2);
    return '$m/$y';
  }

  double get availableLimit => spendingLimit - spentThisMonth;

  // ── JSON ───────────────────────────────────────────────────

  factory BankCardModel.fromJson(Map<String, dynamic> json) => BankCardModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        maskedNumber: json['maskedNumber'] as String,
        last4: json['last4'] as String,
        holderName: json['holderName'] as String,
        expiryMonth: json['expiryMonth'] as int,
        expiryYear: json['expiryYear'] as int,
        cardType: CardType.values.firstWhere(
          (e) => e.name == json['cardType'],
          orElse: () => CardType.virtual,
        ),
        network: CardNetwork.values.firstWhere(
          (e) => e.name == json['network'],
          orElse: () => CardNetwork.visa,
        ),
        status: CardStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => CardStatus.active,
        ),
        spendingLimit: (json['spendingLimit'] as num).toDouble(),
        spentThisMonth: (json['spentThisMonth'] as num).toDouble(),
        isDefault: json['isDefault'] as bool? ?? false,
        color: json['color'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'masked_number': maskedNumber,
        'last4': last4,
        'holder_name': holderName,
        'expiry_month': expiryMonth,
        'expiry_year': expiryYear,
        'card_type': cardType.name,
        'network': network.name,
        'status': status.name,
        'spending_limit': spendingLimit,
        'spent_this_month': spentThisMonth,
        'is_default': isDefault,
        'color': color,
        'created_at': createdAt.toIso8601String(),
      };

  BankCardModel copyWith({
    String? holderName,
    CardStatus? status,
    double? spendingLimit,
    double? spentThisMonth,
    bool? isDefault,
  }) =>
      BankCardModel(
        id: id,
        userId: userId,
        maskedNumber: maskedNumber,
        last4: last4,
        holderName: holderName ?? this.holderName,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        cardType: cardType,
        network: network,
        status: status ?? this.status,
        spendingLimit: spendingLimit ?? this.spendingLimit,
        spentThisMonth: spentThisMonth ?? this.spentThisMonth,
        isDefault: isDefault ?? this.isDefault,
        color: color,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [id, status, isDefault];
}
