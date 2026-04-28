import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/savings_provider.dart';
import '../../models/safelock_model.dart';

class SafeLockDetailScreen extends StatelessWidget {
  final String safeLockId;
  const SafeLockDetailScreen({super.key, required this.safeLockId});

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsProvider>();
    final lock = savings.safeLocks.where((l) => l.id == safeLockId).firstOrNull;

    if (lock == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const EmptyState(emoji: '🔍', title: 'SafeLock introuvable', subtitle: ''),
      );
    }

    final progress = (lock.elapsedDays / lock.duration).clamp(0.0, 1.0);
    final isMatured = lock.status == SafeLockStatus.matured;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            backgroundColor: AppColors.info,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.info, AppColors.infoDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 56),
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_rounded,
                            color: Colors.white, size: 32),
                      ),
                      const SizedBox(height: 8),
                      Text(lock.name,
                          style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text('${lock.duration} jours • ${lock.interestRate.toStringAsFixed(0)}%/an',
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
                  // Main stats card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10)
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatItem(
                                  label: 'Bloqué',
                                  value: AppFormatters.formatAmount(lock.amount),
                                  icon: Icons.lock_outline_rounded,
                                  color: AppColors.info),
                            ),
                            const SizedBox(width: 1, height: 60),
                            const VerticalDivider(),
                            Expanded(
                              child: _StatItem(
                                label: 'Intérêts',
                                value: '+${AppFormatters.formatAmount(lock.estimatedInterest)}',
                                icon: Icons.percent_rounded,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total à l\'échéance',
                                style: GoogleFonts.poppins(
                                    fontSize: 14, color: AppColors.textSecondary)),
                            Text(AppFormatters.formatAmount(lock.totalAtMaturity),
                                style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.info)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Progress
                        LinearPercentIndicator(
                          lineHeight: 8,
                          percent: progress,
                          backgroundColor: AppColors.borderLight,
                          progressColor: isMatured ? AppColors.success : AppColors.info,
                          barRadius: const Radius.circular(4),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Début: ${AppFormatters.formatDate(lock.startDate)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 11, color: AppColors.textSecondary)),
                            Text('Fin: ${AppFormatters.formatDate(lock.maturityDate)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (!isMatured)
                          Center(
                            child: Text(
                              '⏳ ${lock.remainingDays} jours restants',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.info),
                            ),
                          )
                        else
                          Center(
                            child: StatusBadge(
                                label: '✅ Arrivé à maturité',
                                color: AppColors.success),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Details
                  BeogoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Détails',
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        _DetailRow('Taux d\'intérêt', '${lock.interestRate.toStringAsFixed(0)}%/an'),
                        _DetailRow('Durée', '${lock.duration} jours'),
                        _DetailRow('Pénalité retrait anticipé', '-2% du capital'),
                        _DetailRow('Créé le', AppFormatters.formatDate(lock.startDate)),
                        _DetailRow('Statut', lock.statusLabel),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (isMatured) ...[
                    BeogoButton(
                      label: '⬆️  Débloquer ${AppFormatters.formatAmount(lock.totalAtMaturity)}',
                      onPressed: () async {
                        final savings = context.read<SavingsProvider>();
                        await savings.unlockSafeLock(lock.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${AppFormatters.formatAmount(lock.totalAtMaturity)} débloqués ! 🎉'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                          context.pop();
                        }
                      },
                    ),
                  ] else ...[
                    BeogoButton.destructive(
                      label: 'Débloquer en avance (pénalité 2%)',
                      onPressed: () {
                        _showEarlyUnlockWarning(context, lock, savings);
                      },
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Vous perdrez ${AppFormatters.formatAmount(lock.amount * 0.02)} en pénalités',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.error),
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

  void _showEarlyUnlockWarning(
      BuildContext context, SafeLockModel lock, SavingsProvider savings) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('⚠️ Déverrouillage anticipé'),
        content: Text(
            'Vous perdrez ${AppFormatters.formatAmount(lock.amount * 0.02)} de pénalités. Continuer ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              await savings.unlockSafeLock(lock.id, earlyPenalty: true);
              if (context.mounted) context.pop();
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatItem(
      {required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textSecondary)),
          const Spacer(),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
