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
import '../../models/savings_goal_model.dart';

class CreateGoalScreen extends StatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  GoalCategory _category = GoalCategory.other;
  DateTime? _targetDate;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    final savings = context.read<SavingsProvider>();

    final amount = double.tryParse(
            _amountCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;

    final ok = await savings.createGoal(
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      targetAmount: amount,
      targetDate: _targetDate,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Objectif "${_nameCtrl.text}" créé avec succès ! 🎯'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      context.pop();
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _targetDate = picked);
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
        title: const Text('Nouvel objectif'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category
              Text('Catégorie',
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.goalCategories.map((cat) {
                  final catId = cat['id'] as String;
                  final emoji = cat['emoji'] as String;
                  final name = cat['name'] as String;
                  final color = Color(cat['color'] as int);
                  final isSelected = _category.name == catId ||
                      (_category == GoalCategory.realEstate && catId == 'real_estate');

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _category = GoalCategory.values.firstWhere(
                          (e) => e.name == catId || (e.name == 'realEstate' && catId == 'real_estate'),
                          orElse: () => GoalCategory.other,
                        );
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.15)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? color : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(emoji),
                          const SizedBox(width: 6),
                          Text(name,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected ? color : AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              BeogoTextField(
                label: 'Nom de l\'objectif',
                hint: 'Ex: Mon Mariage, Études, iPhone...',
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null,
              ),
              const SizedBox(height: 16),

              BeogoTextField(
                label: 'Description (optionnel)',
                hint: 'Décrivez votre objectif...',
                controller: _descCtrl,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              AmountTextField(
                controller: _amountCtrl,
                label: 'Montant cible',
                hint: '100 000',
                validator: (v) {
                  final a = double.tryParse(
                          v?.replaceAll(RegExp(r'[^\d]'), '') ?? '') ?? 0;
                  return a < 1000 ? 'Minimum 1 000 FCFA' : null;
                },
              ),
              const SizedBox(height: 16),

              // Target date
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _targetDate == null
                              ? 'Date cible (optionnel)'
                              : AppFormatters.formatDate(_targetDate!),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: _targetDate == null
                                ? AppColors.textDisabled
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (_targetDate != null)
                        GestureDetector(
                          onTap: () => setState(() => _targetDate = null),
                          child: const Icon(Icons.close_rounded,
                              color: AppColors.textSecondary, size: 18),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              BeogoButton(
                label: 'Créer l\'objectif 🎯',
                onPressed: _create,
                isLoading: savings.isLoading,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
