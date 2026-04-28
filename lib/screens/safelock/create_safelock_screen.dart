import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/savings_provider.dart';

class CreateSafeLockScreen extends StatefulWidget {
  const CreateSafeLockScreen({super.key});

  @override
  State<CreateSafeLockScreen> createState() => _CreateSafeLockScreenState();
}

class _CreateSafeLockScreenState extends State<CreateSafeLockScreen> {
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  int _selectedDuration = 90; // days

  double get _amount =>
      double.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;

  double get _rate => AppConstants.getSafeLockRate(_selectedDuration);
  double get _interest =>
      _amount * (_rate / 100) * (_selectedDuration / 365);
  double get _total => _amount + _interest;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_nameCtrl.text.isEmpty || _amount < AppConstants.minSafeLock) return;
    final savings = context.read<SavingsProvider>();
    final ok = await savings.createSafeLock(
      name: _nameCtrl.text.trim(),
      amount: _amount,
      duration: _selectedDuration,
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('SafeLock "${_nameCtrl.text}" créé ! 🔒'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Nouveau SafeLock'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Duration selector
            Text('Durée de blocage',
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            ...AppConstants.safeLockDurations.map((d) {
              final days = d['days'] as int;
              final label = d['label'] as String;
              final rate = d['rate'] as double;
              final isSelected = _selectedDuration == days;
              return GestureDetector(
                onTap: () => setState(() => _selectedDuration = days),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    color: isSelected ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lock_rounded,
                          color: isSelected ? Colors.white : AppColors.info,
                          size: 22),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label,
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary)),
                          Text('Taux : $rate % / an',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : AppColors.textSecondary)),
                        ],
                      ),
                      const Spacer(),
                      if (days >= 180)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.2)
                                : AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '⭐ Populaire',
                            style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.secondaryDark),
                          ),
                        ),
                      if (isSelected)
                        const Icon(Icons.check_circle_rounded,
                            color: Colors.white, size: 20),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),

            BeogoTextField(
              label: 'Nom du SafeLock',
              hint: 'Ex: Épargne Urgence',
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null,
            ),
            const SizedBox(height: 16),

            AmountTextField(
              controller: _amountCtrl,
              label: 'Montant à bloquer',
              hint: AppConstants.minSafeLock.toStringAsFixed(0),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 4),
            Text(
              'Minimum: ${AppFormatters.formatAmount(AppConstants.minSafeLock)}',
              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),

            // Projection
            if (_amount >= AppConstants.minSafeLock)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Montant bloqué',
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: AppColors.textSecondary)),
                        Text(AppFormatters.formatAmount(_amount),
                            style: GoogleFonts.poppins(
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Intérêts gagnés',
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: AppColors.textSecondary)),
                        Text('+${AppFormatters.formatAmount(_interest)}',
                            style: GoogleFonts.poppins(
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: AppColors.success)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('À l\'échéance',
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        Text(AppFormatters.formatAmount(_total),
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.bold,
                                color: AppColors.info)),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),
            BeogoButton(
              label: 'Créer le SafeLock 🔒',
              onPressed: _amount >= AppConstants.minSafeLock &&
                      _nameCtrl.text.isNotEmpty
                  ? _create
                  : null,
              isLoading: savings.isLoading,
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                '⚠️ L\'argent est inaccessible jusqu\'à l\'échéance',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
