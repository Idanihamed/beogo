import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/investment_provider.dart';

class AdminInvestmentSettingsScreen extends StatefulWidget {
  const AdminInvestmentSettingsScreen({super.key});

  @override
  State<AdminInvestmentSettingsScreen> createState() =>
      _AdminInvestmentSettingsScreenState();
}

class _AdminInvestmentSettingsScreenState
    extends State<AdminInvestmentSettingsScreen> {
  late TextEditingController _rateController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final inv = context.read<InvestmentProvider>();
    _rateController = TextEditingController(
      text: (inv.investmentSettings?.tauxConversion ?? 1000).toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  void _saveRate() async {
    final newRate = double.tryParse(_rateController.text);
    if (newRate == null || newRate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer une valeur valide'),
          backgroundColor: Color(0xFFf44336),
        ),
      );
      return;
    }

    final inv = context.read<InvestmentProvider>();
    final success = await inv.updateConversionRate(newRate);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? 'Taux de conversion mis à jour avec succès'
              : 'Erreur lors de la mise à jour'),
          backgroundColor:
              success ? AppColors.success : const Color(0xFFf44336),
        ),
      );

      if (success) {
        setState(() {
          _isEditing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InvestmentProvider>();
    final settings = inv.investmentSettings;
    final riskStats = inv.getRiskAllocationStats();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Paramètres d\'investissement'),
      ),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section Taux de conversion
                  Text(
                    'Taux de conversion unité-XOF',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Taux actuel',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '1 unité = ${AppFormatters.formatAmount(settings.tauxConversion)} XOF',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (!_isEditing)
                          BeogoButton(
                            label: 'Modifier le taux',
                            onPressed: () {
                              setState(() => _isEditing = true);
                            },
                          )
                        else ...[
                          BeogoTextField(
                            label: 'Nouveau taux (XOF par unité)',
                            controller: _rateController,
                            keyboardType: TextInputType.number,
                            suffix: Text(
                              'XOF',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: BeogoButton(
                                  label: 'Annuler',
                                  isOutlined: true,
                                  onPressed: () {
                                    setState(() => _isEditing = false);
                                    _rateController.text =
                                        settings.tauxConversion
                                            .toStringAsFixed(0);
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: BeogoButton(
                                  label: 'Enregistrer',
                                  onPressed: _saveRate,
                                  isLoading: inv.isLoading,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section Paramètres minima
                  Text(
                    'Paramètres minima',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _buildSettingRow(
                          label: 'Unité minimum',
                          value:
                              '${settings.uniteMinimum} unité(s)',
                        ),
                        Divider(
                          color: AppColors.border,
                          height: 16,
                        ),
                        _buildSettingRow(
                          label: 'Montant minimum',
                          value: AppFormatters.formatAmount(
                              settings.montantMinimum),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section Statistiques de risque
                  Text(
                    'Statistiques d\'allocation de risque',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _buildRiskAllocationRow(
                          label: 'Faible risque',
                          montant: riskStats['faible'] ?? 0,
                          color: const Color(0xFF4CAF50),
                        ),
                        Divider(
                          color: AppColors.border,
                          height: 16,
                        ),
                        _buildRiskAllocationRow(
                          label: 'Risque modéré',
                          montant: riskStats['modere'] ?? 0,
                          color: const Color(0xFFFFC107),
                        ),
                        Divider(
                          color: AppColors.border,
                          height: 16,
                        ),
                        _buildRiskAllocationRow(
                          label: 'Risque élevé',
                          montant: riskStats['fort'] ?? 0,
                          color: const Color(0xFFF44336),
                        ),
                        Divider(
                          color: AppColors.border,
                          height: 16,
                        ),
                        _buildRiskAllocationRow(
                          label: 'Total investi',
                          montant: riskStats['total'] ?? 0,
                          color: AppColors.primary,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section État du système
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          settings.actif
                              ? Icons.check_circle
                              : Icons.cancel_outlined,
                          color: settings.actif
                              ? AppColors.success
                              : AppColors.error,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'État du système',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                settings.actif
                                    ? 'Système d\'investissement actif'
                                    : 'Système d\'investissement inactif',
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
                ],
              ),
            ),
    );
  }

  Widget _buildSettingRow({
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildRiskAllocationRow({
    required String label,
    required double montant,
    required Color color,
    bool isBold = false,
  }) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          AppFormatters.formatAmount(montant),
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
