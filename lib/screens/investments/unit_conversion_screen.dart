import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/investment_provider.dart';

class UnitConversionScreen extends StatefulWidget {
  final String projectId;

  const UnitConversionScreen({
    super.key,
    required this.projectId,
  });

  @override
  State<UnitConversionScreen> createState() => _UnitConversionScreenState();
}

class _UnitConversionScreenState extends State<UnitConversionScreen> {
  final _montantCtrl = TextEditingController();
  int _selectedUnits = 0;
  double _selectedMontant = 0;

  @override
  void dispose() {
    _montantCtrl.dispose();
    super.dispose();
  }

  void _updateUnits({required int units}) {
    final inv = context.read<InvestmentProvider>();
    final tauxConversion = inv.investmentSettings?.tauxConversion ?? 1000;
    final montant = (units * tauxConversion).toDouble();

    setState(() {
      _selectedUnits = units;
      _selectedMontant = montant;
      _montantCtrl.text = montant.toStringAsFixed(0);
    });
  }

  void _updateFromMontant(String value) {
    if (value.isEmpty) {
      setState(() {
        _selectedMontant = 0;
        _selectedUnits = 0;
      });
      return;
    }

    try {
      final montant = double.parse(value);
      final inv = context.read<InvestmentProvider>();
      final tauxConversion = inv.investmentSettings?.tauxConversion ?? 1000;
      final units = (montant / tauxConversion).toInt();

      setState(() {
        _selectedMontant = montant;
        _selectedUnits = units;
      });
    } catch (e) {
      // Invalid input
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InvestmentProvider>();
    final project = inv.getProjectById(widget.projectId);
    final settings = inv.investmentSettings;

    if (project == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const Center(child: Text('Projet introuvable')),
      );
    }

    if (settings == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const Center(child: Text('Configuration non disponible')),
      );
    }

    final tauxConversion = settings.tauxConversion;
    final gains = project.calculateGains(_selectedMontant);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Convertir en unités'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info sur le projet
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Text(project.emoji, style: const TextStyle(fontSize: 30)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.nom,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${project.tauxRendementCible.toStringAsFixed(0)}% rendement cible',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Explication du taux de conversion
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppColors.info),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Taux de conversion',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                        Text(
                          '1 unité = ${AppFormatters.formatAmount(tauxConversion)} XOF',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Saisie du montant
            Text(
              'Montant à convertir',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            BeogoTextField(
              label: 'Montant en XOF',
              hint: '0',
              controller: _montantCtrl,
              keyboardType: TextInputType.number,
              suffixText: 'XOF',
              onChanged: _updateFromMontant,
            ),
            const SizedBox(height: 24),

            // Affichage des unités
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Unités que vous recevrez',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_selectedUnits',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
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
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'unités',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Raccourcis de montants courants
            Text(
              'Montants rapides',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildQuickAmountButton(
                  montant: 10000,
                  tauxConversion: tauxConversion,
                ),
                _buildQuickAmountButton(
                  montant: 50000,
                  tauxConversion: tauxConversion,
                ),
                _buildQuickAmountButton(
                  montant: 100000,
                  tauxConversion: tauxConversion,
                ),
                _buildQuickAmountButton(
                  montant: 500000,
                  tauxConversion: tauxConversion,
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Récapitulatif gains
            if (_selectedMontant > 0) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Montant investi',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        Text(
                          AppFormatters.formatAmount(_selectedMontant),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Gains estimés',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        Text(
                          AppFormatters.formatAmount(gains),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Divider(color: AppColors.border),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Montant total estimé',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          AppFormatters.formatAmount(_selectedMontant + gains),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],

            // Bouton confirmer
            BeogoButton(
              label: 'Confirmer cette conversion',
              onPressed: _selectedUnits > 0
                  ? () {
                      context.pop({
                        'montant': _selectedMontant,
                        'units': _selectedUnits,
                        'tauxConversion': tauxConversion,
                      });
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAmountButton({
    required double montant,
    required double tauxConversion,
  }) {
    final units = (montant / tauxConversion).toInt();
    return GestureDetector(
      onTap: () => _updateUnits(units: units),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _selectedMontant == montant
                ? AppColors.primary
                : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              '${montant.toInt()}',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _selectedMontant == montant
                    ? AppColors.primary
                  : AppColors.textPrimary,
              ),
            ),
            Text(
              '$units u',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
