import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../providers/investment_provider.dart';
import '../../models/investment_project_model.dart';

class RiskAllocationScreen extends StatefulWidget {
  final String projectId;
  final double montantInvesti;

  const RiskAllocationScreen({
    super.key,
    required this.projectId,
    required this.montantInvesti,
  });

  @override
  State<RiskAllocationScreen> createState() => _RiskAllocationScreenState();
}

class _RiskAllocationScreenState extends State<RiskAllocationScreen> {
  late double _pourcentageFaible;
  late double _pourcentageModere;
  late double _pourcentageFort;

  @override
  void initState() {
    super.initState();
    // Initialiser avec une distribution équilibrée
    _pourcentageFaible = 33.33;
    _pourcentageModere = 33.33;
    _pourcentageFort = 33.34;
  }

  void _updatePercentages(double faible, double modere, double fort) {
    setState(() {
      _pourcentageFaible = faible;
      _pourcentageModere = modere;
      _pourcentageFort = fort;
    });
  }

  double _getRemainingPercentage() {
    final total = _pourcentageFaible + _pourcentageModere + _pourcentageFort;
    return 100 - total;
  }

  bool get _isValid {
    final remaining = _getRemainingPercentage();
    return remaining.abs() < 0.1;
  }

  double _getMontantPourRisque(RiskLevel level) {
    final pourcentage = level == RiskLevel.faible
        ? _pourcentageFaible
        : level == RiskLevel.modere
            ? _pourcentageModere
            : _pourcentageFort;
    return (widget.montantInvesti * pourcentage) / 100;
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InvestmentProvider>();
    final project = inv.getProjectById(widget.projectId);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const Center(child: Text('Projet introuvable')),
      );
    }

    final totalPercentage = _pourcentageFaible + _pourcentageModere + _pourcentageFort;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Allocation de risque'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Montant total à investir
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Montant à investir',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppFormatters.formatAmount(widget.montantInvesti),
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'XOF',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.info,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Titre section allocation
            Text(
              'Répartition des risques',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choisissez comment répartir votre investissement entre les différents niveaux de risque',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Sliders pour les risques
            _buildRiskSlider(
              label: 'Faible risque',
              percentage: _pourcentageFaible,
              color: const Color(0xFF4CAF50),
              onChanged: (value) {
                final modore = _pourcentageModere;
                final fort = 100 - value - modore;
                if (fort >= 0 && fort <= 100) {
                  _updatePercentages(value, modore, fort);
                }
              },
            ),
            const SizedBox(height: 20),
            _buildRiskSlider(
              label: 'Risque modéré',
              percentage: _pourcentageModere,
              color: const Color(0xFFFFC107),
              onChanged: (value) {
                final faible = _pourcentageFaible;
                final fort = 100 - faible - value;
                if (fort >= 0 && fort <= 100) {
                  _updatePercentages(faible, value, fort);
                }
              },
            ),
            const SizedBox(height: 20),
            _buildRiskSlider(
              label: 'Risque élevé',
              percentage: _pourcentageFort,
              color: const Color(0xFFF44336),
              onChanged: (value) {
                final faible = _pourcentageFaible;
                final modore = 100 - faible - value;
                if (modore >= 0 && modore <= 100) {
                  _updatePercentages(faible, modore, value);
                }
              },
            ),

            // Indicateur total
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${totalPercentage.toStringAsFixed(2)}%',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _isValid ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
            if (!_isValid)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Les pourcentages doivent totaliser 100%',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.error,
                  ),
                ),
              ),

            // Résumé de l'investissement par risque
            const SizedBox(height: 32),
            Text(
              'Récapitulatif',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRiskSummary(
              label: 'Faible risque',
              amount: _getMontantPourRisque(RiskLevel.faible),
              percentage: _pourcentageFaible,
              color: const Color(0xFF4CAF50),
            ),
            const SizedBox(height: 12),
            _buildRiskSummary(
              label: 'Risque modéré',
              amount: _getMontantPourRisque(RiskLevel.modere),
              percentage: _pourcentageModere,
              color: const Color(0xFFFFC107),
            ),
            const SizedBox(height: 12),
            _buildRiskSummary(
              label: 'Risque élevé',
              amount: _getMontantPourRisque(RiskLevel.fort),
              percentage: _pourcentageFort,
              color: const Color(0xFFF44336),
            ),

            const SizedBox(height: 32),

            // Bouton confirmer
            BeogoButton(
              label: 'Confirmer cette allocation',
              onPressed: _isValid
                  ? () {
                      context.pop({
                        'pourcentageFaible': _pourcentageFaible,
                        'pourcentageModere': _pourcentageModere,
                        'pourcentageFort': _pourcentageFort,
                      });
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskSlider({
    required String label,
    required double percentage,
    required Color color,
    required Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${percentage.toStringAsFixed(1)}%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Slider(
          value: percentage,
          min: 0,
          max: 100,
          divisions: 100,
          activeColor: color,
          inactiveColor: color.withValues(alpha: 0.2),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildRiskSummary({
    required String label,
    required double amount,
    required double percentage,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            AppFormatters.formatAmount(amount),
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
