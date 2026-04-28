import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/savings_provider.dart';
import '../../models/safelock_model.dart';

class SafeLockListScreen extends StatefulWidget {
  const SafeLockListScreen({super.key});

  @override
  State<SafeLockListScreen> createState() => _SafeLockListScreenState();
}

class _SafeLockListScreenState extends State<SafeLockListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SavingsProvider>().loadSavingsData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 160,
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
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('SafeLock 🔒',
                                  style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              Text('Bloquez et gagnez jusqu\'à 10%/an',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.white.withValues(alpha: 0.85))),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppFormatters.formatAmountCompact(
                                  savings.totalLockedAmount),
                              style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                            Text('Bloqué',
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.white.withValues(alpha: 0.8))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: savings.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.info))
            : savings.safeLocks.isEmpty
                ? EmptyState(
                    emoji: '🔐',
                    title: 'Pas de SafeLock',
                    subtitle:
                        'Bloquez votre argent et gagnez des intérêts garantis',
                    buttonLabel: 'Créer un SafeLock',
                    onAction: () => context.push('/safelock/create'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: savings.safeLocks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _SafeLockCard(
                      lock: savings.safeLocks[i],
                      onTap: () => context.push('/safelock/${savings.safeLocks[i].id}'),
                    ),
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/safelock/create'),
        backgroundColor: AppColors.info,
        icon: const Icon(Icons.lock_rounded, color: Colors.white),
        label: Text('Nouveau SafeLock',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _SafeLockCard extends StatelessWidget {
  final SafeLockModel lock;
  final VoidCallback onTap;

  const _SafeLockCard({required this.lock, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final progress = lock.elapsedDays / lock.duration;
    final statusColor = _statusColor(lock.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.lock_rounded,
                      color: AppColors.info, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lock.name,
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      Text('${lock.duration} jours • ${lock.interestRate.toStringAsFixed(0)}%/an',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                StatusBadge(label: lock.statusLabel, color: statusColor),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Montant',
                          style: GoogleFonts.poppins(
                              fontSize: 10, color: AppColors.textSecondary)),
                      Text(AppFormatters.formatAmount(lock.amount),
                          style: GoogleFonts.poppins(
                              fontSize: 15, fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Intérêts estimés',
                        style: GoogleFonts.poppins(
                            fontSize: 10, color: AppColors.textSecondary)),
                    Text(
                        '+${AppFormatters.formatAmount(lock.estimatedInterest)}',
                        style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.bold,
                            color: AppColors.success)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearPercentIndicator(
              lineHeight: 6,
              percent: progress.clamp(0.0, 1.0),
              backgroundColor: AppColors.borderLight,
              progressColor: AppColors.info,
              barRadius: const Radius.circular(3),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${lock.elapsedDays}j écoulés',
                    style: GoogleFonts.poppins(
                        fontSize: 10, color: AppColors.textSecondary)),
                Text('Échéance: ${AppFormatters.formatDate(lock.maturityDate)}',
                    style: GoogleFonts.poppins(
                        fontSize: 10, fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(SafeLockStatus s) {
    switch (s) {
      case SafeLockStatus.active: return AppColors.info;
      case SafeLockStatus.matured: return AppColors.success;
      case SafeLockStatus.unlocked: return AppColors.textSecondary;
      case SafeLockStatus.cancelled: return AppColors.error;
    }
  }
}
