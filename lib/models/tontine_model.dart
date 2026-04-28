import 'package:equatable/equatable.dart';

enum TontineStatus { pending, active, completed, cancelled, paused }
enum TontineFrequency { daily, weekly, biweekly, monthly }
enum TontineMemberStatus { active, suspended, left }

class TontineModel extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String adminUserId;
  final double contributionAmount;
  final TontineFrequency contributionFrequency;
  final int maxMembers;
  final int currentMembers;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? nextPaymentDate;
  final int currentRound;
  final TontineStatus status;
  final bool isPrivate;
  final String inviteCode;
  final List<TontineMemberModel> members;
  final DateTime createdAt;

  const TontineModel({
    required this.id,
    required this.name,
    this.description,
    required this.adminUserId,
    required this.contributionAmount,
    required this.contributionFrequency,
    required this.maxMembers,
    required this.currentMembers,
    this.startDate,
    this.endDate,
    this.nextPaymentDate,
    this.currentRound = 1,
    this.status = TontineStatus.pending,
    this.isPrivate = false,
    required this.inviteCode,
    this.members = const [],
    required this.createdAt,
  });

  double get totalPot => contributionAmount * currentMembers;
  double get myTotalContribution => contributionAmount * currentRound;
  bool get isFull => currentMembers >= maxMembers;
  int get totalCycles => maxMembers;
  int get currentCycle => currentRound;

  String? get nextBeneficiary {
    try {
      return members.firstWhere((m) => !m.hasReceivedPot).name;
    } catch (_) {
      return null;
    }
  }

  String get frequencyLabel {
    switch (contributionFrequency) {
      case TontineFrequency.daily: return 'Quotidienne';
      case TontineFrequency.weekly: return 'Hebdomadaire';
      case TontineFrequency.biweekly: return 'Bimensuelle';
      case TontineFrequency.monthly: return 'Mensuelle';
    }
  }

  String get statusLabel {
    switch (status) {
      case TontineStatus.pending: return 'En attente';
      case TontineStatus.active: return 'Active';
      case TontineStatus.completed: return 'Terminée';
      case TontineStatus.cancelled: return 'Annulée';
      case TontineStatus.paused: return 'Suspendue';
    }
  }

  @override
  List<Object?> get props => [id, name, status];
}

class TontineMemberModel extends Equatable {
  final String id;
  final String tontineId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final int position;
  final bool hasReceived;
  final DateTime? receivedAt;
  final double totalContributed;
  final TontineMemberStatus status;
  final DateTime joinedAt;

  const TontineMemberModel({
    required this.id,
    required this.tontineId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.position,
    this.hasReceived = false,
    this.receivedAt,
    this.totalContributed = 0,
    this.status = TontineMemberStatus.active,
    required this.joinedAt,
  });

  /// Alias for userName
  String get name => userName;

  /// Alias for hasReceived
  bool get hasReceivedPot => hasReceived;

  @override
  List<Object?> get props => [id, userId, position];
}
