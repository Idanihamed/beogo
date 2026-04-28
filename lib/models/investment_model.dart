import 'package:equatable/equatable.dart';

enum InvestmentStatus {
  enAttentePaiement,
  actif,
  termine,
  annule,
  suspendu,
}

class InvestmentModel extends Equatable {
  final String id;
  final String userId;
  final String projetId;
  final String projetNom;
  final String projetEmoji;
  final String projetSecteur;
  final int nombreUnites;
  final double prixUnitaire;
  final double montantInvesti;
  final double tauxRendement;
  final double gainsEstimes;
  final double gainsRealises;
  final double montantTotal;
  final DateTime? dateDebut;
  final DateTime? dateEcheance;
  final int duree; // months
  final InvestmentStatus statut;
  final double performanceActuelle;
  final double valeurActuelle;
  final DateTime? prochaineDividende;
  final String dividendeFrequence;
  final DateTime createdAt;
  // Allocation de risque
  final double? pourcentageFaible;
  final double? pourcentageModere;
  final double? pourcentageFort;
  // Taux utilisé pour la conversion unités
  final double? tauxConversion;

  const InvestmentModel({
    required this.id,
    required this.userId,
    required this.projetId,
    required this.projetNom,
    required this.projetEmoji,
    required this.projetSecteur,
    required this.nombreUnites,
    required this.prixUnitaire,
    required this.montantInvesti,
    required this.tauxRendement,
    required this.gainsEstimes,
    this.gainsRealises = 0,
    required this.montantTotal,
    this.dateDebut,
    this.dateEcheance,
    required this.duree,
    this.statut = InvestmentStatus.actif,
    this.performanceActuelle = 0,
    required this.valeurActuelle,
    this.prochaineDividende,
    this.dividendeFrequence = 'a_echeance',
    required this.createdAt,
    this.pourcentageFaible,
    this.pourcentageModere,
    this.pourcentageFort,
    this.tauxConversion,
  });

  double get rendementActuel =>
      montantInvesti > 0 ? ((valeurActuelle - montantInvesti) / montantInvesti * 100) : 0;

  bool get isProfit => valeurActuelle >= montantInvesti;

  String get statusLabel {
    switch (statut) {
      case InvestmentStatus.enAttentePaiement: return 'En attente';
      case InvestmentStatus.actif: return 'Actif';
      case InvestmentStatus.termine: return 'Terminé';
      case InvestmentStatus.annule: return 'Annulé';
      case InvestmentStatus.suspendu: return 'Suspendu';
    }
  }

  factory InvestmentModel.fromJson(Map<String, dynamic> json) {
    final project = json['project'] ?? {};
    return InvestmentModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      projetId: json['projectId'] as String,
      projetNom: project['title'] as String? ?? 'Projet',
      projetEmoji: _getEmojiForCategory(project['category'] as String?),
      projetSecteur: project['category'] as String? ?? 'Divers',
      nombreUnites: ((json['amount'] as num? ?? 0) / (project['minInvestment'] as num? ?? 1000)).floor(),
      prixUnitaire: (project['minInvestment'] as num? ?? 1000).toDouble(),
      montantInvesti: (json['amount'] as num? ?? 0).toDouble(),
      tauxRendement: (json['expectedReturn'] as num? ?? 0).toDouble(),
      gainsEstimes: (json['expectedReturn'] as num? ?? 0).toDouble() / 100 * (json['amount'] as num? ?? 0).toDouble(),
      montantTotal: (json['amount'] as num? ?? 0).toDouble() * (1 + (json['expectedReturn'] as num? ?? 0).toDouble() / 100),
      duree: project['durationMonths'] as int? ?? 12,
      statut: _mapStatus(json['status'] as String?),
      valeurActuelle: (json['amount'] as num? ?? 0).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      dateDebut: DateTime.parse(json['createdAt'] as String),
      dateEcheance: DateTime.parse(json['returnDate'] as String),
    );
  }

  static InvestmentStatus _mapStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'active': return InvestmentStatus.actif;
      case 'completed': return InvestmentStatus.termine;
      case 'cancelled': return InvestmentStatus.annule;
      default: return InvestmentStatus.actif;
    }
  }

  static String _getEmojiForCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'agriculture': return '🚜';
      case 'bétail': return '🐄';
      case 'immobilier': return '🏢';
      case 'énergie': return '⚡';
      default: return '💼';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'projectId': projetId,
        'amount': montantInvesti,
        'expectedReturn': tauxRendement,
        'status': statut.name,
        'createdAt': createdAt.toIso8601String(),
        'returnDate': dateEcheance?.toIso8601String(),
      };

  @override
  List<Object?> get props => [
        id,
        projetId,
        montantInvesti,
        statut,
        pourcentageFaible,
        pourcentageModere,
        pourcentageFort,
        tauxConversion,
      ];
}
