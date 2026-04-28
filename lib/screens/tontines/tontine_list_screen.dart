import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/tontine_provider.dart';
import '../../models/tontine_model.dart';

class TontineListScreen extends StatefulWidget {
  const TontineListScreen({super.key});

  @override
  State<TontineListScreen> createState() => _TontineListScreenState();
}

class _TontineListScreenState extends State<TontineListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TontineProvider>().loadTontines();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TontineProvider>();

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
            backgroundColor: AppColors.secondary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.goldGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Tontines 🤝',
                            style: GoogleFonts.poppins(
                                fontSize: 22, fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text('Épargne collective traditionnelle digitalisée',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.85))),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            ActionChip(
                              label: const Text('+ Créer'),
                              onPressed: () => context.push('/tontines/create'),
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              labelStyle: GoogleFonts.poppins(
                                  color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 10),
                            ActionChip(
                              label: const Text('🔗 Rejoindre'),
                              onPressed: () => context.push('/tontines/join'),
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              labelStyle: GoogleFonts.poppins(
                                  color: Colors.white, fontWeight: FontWeight.w600),
                            ),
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
        body: prov.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.secondary))
            : prov.tontines.isEmpty
                ? EmptyState(
                    emoji: '🤝',
                    title: 'Pas encore de tontine',
                    subtitle: 'Créez ou rejoignez une tontine',
                    buttonLabel: 'Créer une tontine',
                    onAction: () => context.push('/tontines/create'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: prov.tontines.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final t = prov.tontines[i];
                      return _TontineCard(
                        tontine: t,
                        onTap: () => context.push('/tontines/${t.id}'),
                      );
                    },
                  ),
      ),
    );
  }
}

class _TontineCard extends StatelessWidget {
  final TontineModel tontine;
  final VoidCallback onTap;

  const _TontineCard({required this.tontine, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(tontine.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10, offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                      child: Text('🤝', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tontine.name,
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary)),
                      Text(
                        '${tontine.currentMembers}/${tontine.maxMembers} membres',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: _statusLabel(tontine.status),
                  color: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  label: AppFormatters.formatAmount(tontine.contributionAmount),
                  icon: Icons.payments_rounded,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 8),
                _InfoChip(
                  label: _freqLabel(tontine.contributionFrequency),
                  icon: Icons.schedule_rounded,
                  color: AppColors.info,
                ),
                if (tontine.isPrivate) ...[
                  const SizedBox(width: 8),
                  _InfoChip(
                    label: 'Privée',
                    icon: Icons.lock_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            // Members bar
            LinearProgressIndicator(
              value: tontine.currentMembers / tontine.maxMembers,
              backgroundColor: AppColors.borderLight,
              valueColor: AlwaysStoppedAnimation(statusColor),
              borderRadius: BorderRadius.circular(3),
              minHeight: 5,
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(TontineStatus s) {
    switch (s) {
      case TontineStatus.active: return AppColors.success;
      case TontineStatus.pending: return AppColors.warning;
      case TontineStatus.completed: return AppColors.info;
      case TontineStatus.cancelled: return AppColors.error;
      case TontineStatus.paused: return AppColors.textSecondary;
    }
  }

  String _statusLabel(TontineStatus s) {
    switch (s) {
      case TontineStatus.active: return 'Active';
      case TontineStatus.pending: return 'En attente';
      case TontineStatus.completed: return 'Terminée';
      case TontineStatus.cancelled: return 'Annulée';
      case TontineStatus.paused: return 'Suspendue';
    }
  }

  String _freqLabel(TontineFrequency f) {
    switch (f) {
      case TontineFrequency.daily: return 'Quotidien';
      case TontineFrequency.weekly: return 'Hebdo';
      case TontineFrequency.monthly: return 'Mensuel';
      case TontineFrequency.biweekly: return 'Bimensuel';
    }
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _InfoChip({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.poppins(
              fontSize: 11, fontWeight: FontWeight.w500, color: color)),
        ],
      ),
    );
  }
}
