import 'package:equatable/equatable.dart';

enum InvestmentSector { agriculture, btp, energie, pme, tech, textile, mines, transport }
enum RiskLevel { faible, modere, fort }
enum ProjectStatus { brouillon, enCollecte, finance, enCours, termine, annule, suspendu }

class InvestmentProjectModel extends Equatable {
  final String id;
  final String nom;
  final String description;
  final InvestmentSector secteur;
  final String emoji;
  final RiskLevel niveauRisque;
  final double tauxRendementMin;
  final double tauxRendementMax;
  final double tauxRendementCible;
  final double prixUnite;
  final int uniteMin;
  final int unitesTotales;
  final int unitesVendues;
  final double montantCible;
  final double montantCollecte;
  final int dureeMin;
  final int dureeMax;
  final int dureeCible; // months
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final DateTime? dateLimiteInvestissement;
  final String promoteur;
  final bool promoteurVerifie;
  final String? garantieCapital;
  final String? imageUrl;
  final ProjectStatus statut;
  final bool visible;
  final int nombreInvestisseurs;
  final double noteProjet;
  final String dividendeFrequence;
  final DateTime createdAt;

  const InvestmentProjectModel({
    required this.id,
    required this.nom,
    required this.description,
    required this.secteur,
    required this.emoji,
    required this.niveauRisque,
    required this.tauxRendementMin,
    required this.tauxRendementMax,
    required this.tauxRendementCible,
    required this.prixUnite,
    required this.uniteMin,
    required this.unitesTotales,
    required this.unitesVendues,
    required this.montantCible,
    required this.montantCollecte,
    required this.dureeMin,
    required this.dureeMax,
    required this.dureeCible,
    this.dateDebut,
    this.dateFin,
    this.dateLimiteInvestissement,
    required this.promoteur,
    this.promoteurVerifie = false,
    this.garantieCapital,
    this.imageUrl,
    required this.statut,
    this.visible = true,
    this.nombreInvestisseurs = 0,
    this.noteProjet = 0,
    this.dividendeFrequence = 'a_echeance',
    required this.createdAt,
  });

  double get progressPercentage =>
      montantCible > 0 ? (montantCollecte / montantCible * 100).clamp(0, 100) : 0;

  int get unitesDisponibles => unitesTotales - unitesVendues;

  double get montantRestant =>
      (montantCible - montantCollecte).clamp(0, double.infinity);

  String get secteurLabel {
    switch (secteur) {
      case InvestmentSector.agriculture: return 'Agriculture';
      case InvestmentSector.btp: return 'BTP';
      case InvestmentSector.energie: return 'Énergie';
      case InvestmentSector.pme: return 'PME';
      case InvestmentSector.tech: return 'Technologie';
      case InvestmentSector.textile: return 'Textile';
      case InvestmentSector.mines: return 'Mines';
      case InvestmentSector.transport: return 'Transport';
    }
  }

  String get riskLabel {
    switch (niveauRisque) {
      case RiskLevel.faible: return 'Faible';
      case RiskLevel.modere: return 'Modéré';
      case RiskLevel.fort: return 'Fort';
    }
  }

  double calculateGains(double montantInvesti) {
    return montantInvesti * (tauxRendementCible / 100) * dureeCible / 12;
  }

  factory InvestmentProjectModel.fromJson(Map<String, dynamic> json) {
    // Mapping backend fields to Flutter model fields
    return InvestmentProjectModel(
      id: json['id'] as String,
      nom: json['title'] as String,
      description: json['description'] as String,
      secteur: InvestmentSector.values.firstWhere(
        (e) => e.name == (json['category']?.toLowerCase() ?? 'agriculture'),
        orElse: () => InvestmentSector.agriculture,
      ),
      emoji: _getEmojiForCategory(json['category'] as String?),
      niveauRisque: RiskLevel.values.firstWhere(
        (e) => e.name == (json['riskLevel']?.toLowerCase() ?? 'modere'),
        orElse: () => RiskLevel.modere,
      ),
      tauxRendementMin: (json['expectedReturn'] as num? ?? 0).toDouble() - 2,
      tauxRendementMax: (json['expectedReturn'] as num? ?? 0).toDouble() + 5,
      tauxRendementCible: (json['expectedReturn'] as num? ?? 0).toDouble(),
      prixUnite: (json['minInvestment'] as num? ?? 1000).toDouble(),
      uniteMin: 1,
      unitesTotales: ((json['targetAmount'] as num? ?? 1000000) / (json['minInvestment'] as num? ?? 1000)).floor(),
      unitesVendues: ((json['raisedAmount'] as num? ?? 0) / (json['minInvestment'] as num? ?? 1000)).floor(),
      montantCible: (json['targetAmount'] as num? ?? 0).toDouble(),
      montantCollecte: (json['raisedAmount'] as num? ?? 0).toDouble(),
      dureeMin: (json['durationMonths'] as int? ?? 6) - 2,
      dureeMax: (json['durationMonths'] as int? ?? 6) + 6,
      dureeCible: json['durationMonths'] as int? ?? 6,
      promoteur: "Beogo Partner",
      statut: ProjectStatus.values.firstWhere(
        (e) => e.name == (json['status'] ?? 'enCollecte'),
        orElse: () => ProjectStatus.enCollecte,
      ),
      imageUrl: json['imageUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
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
        'title': nom,
        'description': description,
        'category': secteur.name,
        'targetAmount': montantCible,
        'raisedAmount': montantCollecte,
        'expectedReturn': tauxRendementCible,
        'durationMonths': dureeCible,
        'riskLevel': niveauRisque.name,
        'minInvestment': prixUnite,
        'status': statut.name,
        'imageUrl': imageUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, nom, statut];
}
