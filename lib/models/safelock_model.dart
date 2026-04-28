import 'package:equatable/equatable.dart';

enum SafeLockStatus { active, matured, unlocked, cancelled }

class SafeLockModel extends Equatable {
  final String id;
  final String userId;
  final String accountId;
  final String name;
  final double principalAmount;
  final double interestEarned;
  final double totalAmount;
  final double interestRate;
  final int duration; // in days
  final DateTime startDate;
  final DateTime maturityDate;
  final DateTime? unlockedAt;
  final SafeLockStatus status;
  final double earlyUnlockPenalty;
  final DateTime? lastInterestCalculatedAt;
  final DateTime createdAt;

  const SafeLockModel({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.name,
    required this.principalAmount,
    this.interestEarned = 0,
    required this.totalAmount,
    required this.interestRate,
    required this.duration,
    required this.startDate,
    required this.maturityDate,
    this.unlockedAt,
    this.status = SafeLockStatus.active,
    this.earlyUnlockPenalty = 0,
    this.lastInterestCalculatedAt,
    required this.createdAt,
  });

  bool get isMatured =>
      status == SafeLockStatus.matured ||
      DateTime.now().isAfter(maturityDate);

  /// Alias pour principalAmount
  double get amount => principalAmount;

  int get daysRemaining {
    final remaining = maturityDate.difference(DateTime.now()).inDays;
    return remaining < 0 ? 0 : remaining;
  }

  /// Jours restants (alias)
  int get remainingDays => daysRemaining;

  /// Jours écoulés depuis le début
  int get elapsedDays {
    final elapsed = DateTime.now().difference(startDate).inDays;
    return elapsed.clamp(0, duration);
  }

  double get progressPercentage {
    final total = maturityDate.difference(startDate).inDays;
    final elapsed = DateTime.now().difference(startDate).inDays;
    if (total == 0) return 100;
    return (elapsed / total * 100).clamp(0, 100);
  }

  double get estimatedInterest {
    return principalAmount * (interestRate / 100) * duration / 365;
  }

  double get estimatedTotal => principalAmount + estimatedInterest;

  /// Total qui sera versé à l'échéance
  double get totalAtMaturity => estimatedTotal;

  String get statusLabel {
    switch (status) {
      case SafeLockStatus.active:
        return isMatured ? 'Maturé' : 'Actif';
      case SafeLockStatus.matured:
        return 'Maturé';
      case SafeLockStatus.unlocked:
        return 'Débloqué';
      case SafeLockStatus.cancelled:
        return 'Annulé';
    }
  }

  SafeLockModel copyWith({
    String? id,
    String? userId,
    String? accountId,
    String? name,
    double? principalAmount,
    double? interestEarned,
    double? totalAmount,
    double? interestRate,
    int? duration,
    DateTime? startDate,
    DateTime? maturityDate,
    DateTime? unlockedAt,
    SafeLockStatus? status,
    double? earlyUnlockPenalty,
    DateTime? lastInterestCalculatedAt,
    DateTime? createdAt,
  }) {
    return SafeLockModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      accountId: accountId ?? this.accountId,
      name: name ?? this.name,
      principalAmount: principalAmount ?? this.principalAmount,
      interestEarned: interestEarned ?? this.interestEarned,
      totalAmount: totalAmount ?? this.totalAmount,
      interestRate: interestRate ?? this.interestRate,
      duration: duration ?? this.duration,
      startDate: startDate ?? this.startDate,
      maturityDate: maturityDate ?? this.maturityDate,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      status: status ?? this.status,
      earlyUnlockPenalty: earlyUnlockPenalty ?? this.earlyUnlockPenalty,
      lastInterestCalculatedAt:
          lastInterestCalculatedAt ?? this.lastInterestCalculatedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory SafeLockModel.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['startDate'] as String);
    final end = DateTime.parse(json['endDate'] as String);
    return SafeLockModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      accountId: '', // placeholder
      name: json['title'] as String,
      principalAmount: (json['amount'] as num).toDouble(),
      interestEarned: 0, // usually calculated or returned separately
      totalAmount: (json['amount'] as num).toDouble(), // will be updated by UI logic
      interestRate: (json['interestRate'] as num).toDouble(),
      duration: end.difference(start).inDays,
      startDate: start,
      maturityDate: end,
      status: json['status'] == 'unlocked' ? SafeLockStatus.unlocked : SafeLockStatus.active,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': name,
        'amount': principalAmount,
        'interestRate': interestRate,
        'startDate': startDate.toIso8601String(),
        'endDate': maturityDate.toIso8601String(),
        'status': status.name,
      };

  @override
  List<Object?> get props => [id, principalAmount, maturityDate, status];
}

