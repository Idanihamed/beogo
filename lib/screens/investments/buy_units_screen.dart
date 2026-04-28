import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/investment_provider.dart';
import '../../models/investment_project_model.dart';

class BuyUnitsScreen extends StatefulWidget {
  final String projectId;
  const BuyUnitsScreen({super.key, required this.projectId});

  @override
  State<BuyUnitsScreen> createState() => _BuyUnitsScreenState();
}

class _BuyUnitsScreenState extends State<BuyUnitsScreen> {
  int _units = 1;
  final _pinCtrl = TextEditingController();
  double _montant = 0;
  double _tauxConversion = 1000;
  double _pourcentageFaible = 33.33;
  double _pourcentageModere = 33.33;
  double _pourcentageFort = 33.34;
  int _step = 1; // 1=risk allocation, 2=unit conversion, 3=pin, 4=success

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Charger les paramètres lors de l'initialisation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final inv = context.read<InvestmentProvider>();
      if (inv.investmentSettings != null) {
        setState(() {
          _tauxConversion = inv.investmentSettings!.tauxConversion;
        });
      }
    });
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

    _units = (_montant / _tauxConversion).toInt();
    final totalAmount = _montant > 0 ? _montant : (_units * project.prixUnite);
    final gains = project.calculateGains(totalAmount);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: _step == 1 ? () => context.pop() : () => setState(() => _step--),
        ),
        title: Text(_getStepTitle()),
      ),
      body: _step == 4
          ? _buildSuccess(project, totalAmount, gains)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Project info
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Text(project.emoji,
                            style: const TextStyle(fontSize: 30)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(project.nom,
                                  style: GoogleFonts.poppins(
                                      fontSize: 14, fontWeight: FontWeight.w600)),
                              Text(
                                  '${AppFormatters.formatAmount(project.prixUnite)} / unité • ${project.tauxRendementCible.toStringAsFixed(0)}% cible',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Step 1: Risk allocation
                  if (_step == 1) ...[
                    Text(
                      'Répartition des risques',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Choisissez comment répartir votre investissement',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildRiskSlider(
                      label: 'Faible risque',
                      percentage: _pourcentageFaible,
                      color: const Color(0xFF4CAF50),
                      onChanged: (value) {
                        final modere = _pourcentageModere;
                        final fort = 100 - value - modere;
                        if (fort >= 0 && fort <= 100) {
                          setState(() {
                            _pourcentageFaible = value;
                            _pourcentageFort = fort;
                          });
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
                          setState(() {
                            _pourcentageModere = value;
                            _pourcentageFort = fort;
                          });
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
                          setState(() {
                            _pourcentageModere = modore;
                            _pourcentageFort = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    BeogoButton(
                      label: 'Continuer vers la conversion',
                      onPressed: () => setState(() => _step = 2),
                      icon: Icons.arrow_forward_rounded,
                      backgroundColor: AppColors.investOrange,
                    ),
                  ]
                  // Step 2: Unit conversion
                  else if (_step == 2) ...[
                    Text(
                      'Convertir en unités',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '1 unité = ${AppFormatters.formatAmount(_tauxConversion)} XOF',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    BeogoTextField(
                      label: 'Montant en XOF',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      suffixText: 'XOF',
                      onChanged: (value) {
                        setState(() {
                          _montant = double.tryParse(value) ?? 0;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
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
                                '$_units',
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

                    // Summary
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.investOrange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppColors.investOrange.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          _SumRow('Montant à investir',
                              AppFormatters.formatAmount(_montant > 0 ? _montant : totalAmount)),
                          const SizedBox(height: 6),
                          _SumRow('Gains estimés (${project.dureeCible} mois)',
                              '+${AppFormatters.formatAmount(gains)}',
                              valueColor: AppColors.success),
                          const Divider(height: 20),
                          _SumRow('Total estimé à l\'échéance',
                              AppFormatters.formatAmount((_montant > 0 ? _montant : totalAmount) + gains),
                              isBold: true,
                              valueColor: AppColors.investOrange),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    BeogoButton(
                      label: _montant > 0 ? 'Confirmer et continuer' : 'Entrez un montant',
                      onPressed: _montant > 0
                          ? () => setState(() => _step = 3)
                          : null,
                      icon: Icons.lock_rounded,
                      backgroundColor: AppColors.investOrange,
                    ),
                  ]
                  // Step 3: PIN
                  else if (_step == 3) ...[
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppColors.investOrange
                                  .withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.lock_rounded,
                                color: AppColors.investOrange, size: 32),
                          ),
                          const SizedBox(height: 16),
                          Text('Entrez votre PIN',
                              style: GoogleFonts.poppins(
                                  fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(
                            'Pour confirmer l\'investissement de\n${AppFormatters.formatAmount(_montant > 0 ? _montant : totalAmount)}',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 28),
                          BeogoTextField(
                            label: 'PIN (4 chiffres)',
                            hint: '••••',
                            controller: _pinCtrl,
                            obscureText: true,
                            maxLength: 4,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 24),
                          BeogoButton(
                            label: 'Investir ${AppFormatters.formatAmount(_montant > 0 ? _montant : totalAmount)}',
                            onPressed: _pinCtrl.text.length == 4
                                ? () async {
                                    final ok = await inv.invest(
                                      project: project,
                                      units: _units,
                                      pin: _pinCtrl.text,
                                      pourcentageFaible: _pourcentageFaible,
                                      pourcentageModere: _pourcentageModere,
                                      pourcentageFort: _pourcentageFort,
                                      tauxConversion: _tauxConversion,
                                    );
                                    if (ok && context.mounted) {
                                      setState(() => _step = 4);
                                    }
                                  }
                                : null,
                            isLoading: inv.isLoading,
                            backgroundColor: AppColors.investOrange,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSuccess(InvestmentProjectModel project, double amount, double gains) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 24),
          Text('Investissement réussi !',
              style: GoogleFonts.poppins(
                  fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Vous avez investi ${AppFormatters.formatAmount(amount)} dans ce projet.',
            style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Gains estimés : +${AppFormatters.formatAmount(gains)}',
            style: GoogleFonts.poppins(
                fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.success),
          ),
          const SizedBox(height: 48),
          BeogoButton(
            label: 'Voir mon portfolio',
            onPressed: () => context.go('/invest/portfolio'),
            backgroundColor: AppColors.investOrange,
          ),
          const SizedBox(height: 12),
          BeogoButton.outlined(
            label: 'Retour aux projets',
            onPressed: () => context.go('/invest'),
          ),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (_step) {
      case 1:
        return 'Répartition des risques';
      case 2:
        return 'Convertir en unités';
      case 3:
        return 'Confirmer l\'investissement';
      case 4:
        return 'Succès';
      default:
        return 'Investir';
    }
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
}

class _SumRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  const _SumRow(this.label, this.value, {this.isBold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: GoogleFonts.poppins(
            fontSize: 13, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value, style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }
}
