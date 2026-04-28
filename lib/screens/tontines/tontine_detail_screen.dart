import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/tontine_provider.dart';
class TontineDetailScreen extends StatelessWidget {
  final String tontineId;
  const TontineDetailScreen({super.key, required this.tontineId});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TontineProvider>();
    final t = prov.tontines.where((t) => t.id == tontineId).firstOrNull;

    if (t == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const EmptyState(emoji: '🔍', title: 'Tontine introuvable', subtitle: ''),
      );
    }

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
            backgroundColor: AppColors.secondaryDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.goldGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('🤝', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text(t.name,
                            style: GoogleFonts.poppins(
                                fontSize: 20, fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text('${t.currentMembers}/${t.maxMembers} membres',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.8))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats row
                  Row(
                    children: [
                      Expanded(child: _StatCard(
                          label: 'Cotisation',
                          value: AppFormatters.formatAmount(t.contributionAmount),
                          icon: Icons.payments_rounded,
                          color: AppColors.secondary)),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(
                          label: 'Pot actuel',
                          value: AppFormatters.formatAmount(t.totalPot),
                          icon: Icons.account_balance_rounded,
                          color: AppColors.success)),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(
                          label: 'Cycle',
                          value: '${t.currentCycle}/${t.totalCycles}',
                          icon: Icons.loop_rounded,
                          color: AppColors.info)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Next payout
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Prochain bénéficiaire',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.85))),
                            Text(t.nextBeneficiary ?? 'En attente',
                                style: GoogleFonts.poppins(
                                    fontSize: 16, fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ],
                        ),
                        const Spacer(),
                        if (t.nextPaymentDate != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Date',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: Colors.white.withValues(alpha: 0.8))),
                              Text(AppFormatters.formatDate(t.nextPaymentDate!),
                                  style: GoogleFonts.poppins(
                                      fontSize: 13, fontWeight: FontWeight.w600,
                                      color: Colors.white)),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  if (t.description != null && t.description!.isNotEmpty) ...[
                    BeogoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Description',
                              style: GoogleFonts.poppins(
                                  fontSize: 14, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(t.description!,
                              style: GoogleFonts.poppins(
                                  fontSize: 13, color: AppColors.textSecondary
                                  , height: 1.5)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Members list
                  SectionHeader(title: 'Membres (${t.currentMembers})'),
                  const SizedBox(height: 12),
                  ...t.members.map((m) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: m.hasReceivedPot ? AppColors.success.withValues(alpha: 0.3) : AppColors.border,
                            width: m.hasReceivedPot ? 1.5 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Order / Position
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: m.hasReceivedPot ? AppColors.success.withValues(alpha: 0.1) : AppColors.background,
                                shape: BoxShape.circle,
                                border: Border.all(color: m.hasReceivedPot ? AppColors.success.withValues(alpha: 0.5) : AppColors.borderLight),
                              ),
                              child: Text(
                                '#${m.position}',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: m.hasReceivedPot ? AppColors.success : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // User Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.name,
                                    style: GoogleFonts.poppins(
                                        fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    'Cotisé : ${AppFormatters.formatAmount(m.totalContributed)}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            // Status Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: m.hasReceivedPot
                                    ? AppColors.success.withValues(alpha: 0.1)
                                    : AppColors.secondary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    m.hasReceivedPot
                                        ? Icons.check_circle_rounded
                                        : Icons.hourglass_top_rounded,
                                    color: m.hasReceivedPot ? AppColors.success : AppColors.secondaryDark,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    m.hasReceivedPot ? 'A reçu' : 'En attente',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: m.hasReceivedPot ? AppColors.success : AppColors.secondaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 20),

                  // Contribute button
                  BeogoButton(
                    label: 'Cotiser maintenant 💰',
                    onPressed: () async {
                      await prov.contribute(tontineId: t.id, amount: t.contributionAmount);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Cotisation de ${AppFormatters.formatAmount(t.contributionAmount)} payée ! ✅'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    backgroundColor: AppColors.secondaryDark,
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.bold, color: color),
              textAlign: TextAlign.center),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
