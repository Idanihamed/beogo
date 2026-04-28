import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/savings_provider.dart';
import '../../models/savings_goal_model.dart';

class GoalDetailScreen extends StatelessWidget {
  final String goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsProvider>();
    final goal = savings.goals.where((g) => g.id == goalId).firstOrNull;

    if (goal == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const EmptyState(
            emoji: '🔍', title: 'Objectif introuvable', subtitle: ''),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.cardGradient),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      Text(goal.categoryEmoji,
                          style: const TextStyle(fontSize: 56)),
                      const SizedBox(height: 8),
                      Text(goal.name,
                          style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text(goal.categoryLabel,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Épargné',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12, color: AppColors.textSecondary)),
                                Text(AppFormatters.formatAmount(goal.currentAmount),
                                    style: GoogleFonts.poppins(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Objectif',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12, color: AppColors.textSecondary)),
                                Text(AppFormatters.formatAmount(goal.targetAmount),
                                    style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        LinearPercentIndicator(
                          lineHeight: 10,
                          percent: goal.progressPercentage / 100,
                          backgroundColor: AppColors.borderLight,
                          progressColor: goal.isCompleted
                              ? AppColors.success
                              : AppColors.primary,
                          barRadius: const Radius.circular(5),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                              label: '${goal.progressPercentage.toStringAsFixed(0)}% atteint',
                              color: goal.isCompleted
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                            if (goal.targetDate != null)
                              Text(
                                'Échéance: ${AppFormatters.formatDate(goal.targetDate!)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.textSecondary),
                              ),
                          ],
                        ),
                        if (!goal.isCompleted) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Reste : ${AppFormatters.formatAmount(goal.remainingAmount)}',
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Auto Save Info
                  if (goal.autoSaveEnabled) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.autorenew_rounded,
                              color: AppColors.primary, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Épargne automatique active',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary)),
                                Text(
                                  '${AppFormatters.formatAmount(goal.autoSaveAmount)} / ${goal.autoSaveFrequency?.name ?? ''}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Actions
                  if (!goal.isCompleted) ...[
                    SectionHeader(title: 'Actions'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: BeogoButton(
                            label: 'Contribuer',
                            onPressed: () => _showContribute(context, goal),
                            icon: Icons.add_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BeogoButton.outlined(
                            label: 'Auto-Save',
                            onPressed: () => context.push('/savings/auto-save'),
                            icon: Icons.autorenew_rounded,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Text('🎉', style: TextStyle(fontSize: 30)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Félicitations ! Objectif atteint le ${AppFormatters.formatDate(goal.completedAt ?? DateTime.now())}',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showContribute(BuildContext context, SavingsGoalModel goal) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ajouter de l\'argent',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('pour "${goal.name}"',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              AmountTextField(controller: ctrl),
              const SizedBox(height: 20),
              BeogoButton(
                label: 'Contribuer',
                onPressed: () async {
                  final amount = double.tryParse(
                          ctrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
                  if (amount <= 0) return;
                  Navigator.pop(ctx);
                  await context
                      .read<SavingsProvider>()
                      .contributeToGoal(goalId: goal.id, amount: amount);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            '${AppFormatters.formatAmount(amount)} ajoutés ! 👏'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
