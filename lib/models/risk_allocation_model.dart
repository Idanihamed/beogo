import 'package:equatable/equatable.dart';
import 'investment_project_model.dart';

class RiskAllocation extends Equatable {
  final String id;
  final String investmentId;
  final double pourcentageFaible; // 0-100
  final double pourcentageModere; // 0-100
  final double pourcentageFort; // 0-100
  final DateTime createdAt;

  const RiskAllocation({
    required this.id,
    required this.investmentId,
    required this.pourcentageFaible,
    required this.pourcentageModere,
    required this.pourcentageFort,
    required this.createdAt,
  });

  /// Vérifier que les pourcentages totalisent 100%
  bool get isValid {
    final total = pourcentageFaible + pourcentageModere + pourcentageFort;
    return (total - 100).abs() < 0.01; // Tolérance pour arrondis flottants
  }

  /// Étiqette pour affichage
  Map<RiskLevel, double> get allocations => {
    RiskLevel.faible: pourcentageFaible,
    RiskLevel.modere: pourcentageModere,
    RiskLevel.fort: pourcentageFort,
  };

  @override
  List<Object?> get props => [
    id,
    investmentId,
    pourcentageFaible,
    pourcentageModere,
    pourcentageFort,
    createdAt,
  ];
}

/// Configuration globale des paramètres d'investissement
class InvestmentSettings extends Equatable {
  final String id;
  /// Taux de conversion: 1 unité = tauxConversion XOF
  final double tauxConversion; // Ex: 1000 XOF = 1 unité
  /// Unité minimum que l'utilisateur peut acheter
  final int uniteMinimum;
  /// Montant minimum d'investissement en XOF
  final double montantMinimum;
  /// Actif ou non
  final bool actif;
  /// Date de dernière mise à jour
  final DateTime updatedAt;

  const InvestmentSettings({
    required this.id,
    required this.tauxConversion,
    this.uniteMinimum = 1,
    this.montantMinimum = 1000,
    this.actif = true,
    required this.updatedAt,
  });

  /// Convertir un montant en unités
  double convertToUnits(double montant) {
    return montant / tauxConversion;
  }

  /// Convertir des unités en montant
  double convertFromUnits(int units) {
    return (units * tauxConversion).toDouble();
  }

  @override
  List<Object?> get props => [
    id,
    tauxConversion,
    uniteMinimum,
    montantMinimum,
    actif,
    updatedAt,
  ];
}
