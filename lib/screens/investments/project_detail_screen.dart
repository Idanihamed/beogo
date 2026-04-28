import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/investment_provider.dart';

class ProjectDetailScreen extends StatelessWidget {
  final String projectId;
  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InvestmentProvider>();
    final project = inv.getProjectById(projectId);

    if (project == null) {
      return Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
        body: const EmptyState(emoji: '🔍', title: 'Projet introuvable', subtitle: ''),
      );
    }

    final sectorColor = AppColors.sectorColor(project.secteur.name);
    final riskColor = AppColors.riskColor(project.riskLabel);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            backgroundColor: sectorColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [sectorColor, sectorColor.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(project.emoji, style: const TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text(project.nom,
                            style: GoogleFonts.poppins(
                                fontSize: 22, fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            StatusBadge(label: project.secteurLabel, color: Colors.white),
                            const SizedBox(width: 8),
                            StatusBadge(label: project.riskLabel, color: riskColor),
                            const SizedBox(width: 8),
                            if (project.promoteurVerifie)
                              StatusBadge(label: '✅ Vérifié', color: AppColors.success),
                          ],
                        ),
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
                  // Key metrics
                  Row(
                    children: [
                      Expanded(child: _MetricCard(
                        label: 'Rendement cible',
                        value: '${project.tauxRendementMin.toStringAsFixed(0)}-${project.tauxRendementMax.toStringAsFixed(0)}%',
                        icon: Icons.trending_up_rounded,
                        color: AppColors.success,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _MetricCard(
                        label: 'Durée',
                        value: AppFormatters.formatMonths(project.dureeCible),
                        icon: Icons.schedule_rounded,
                        color: AppColors.info,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _MetricCard(
                        label: 'Prix unité',
                        value: AppFormatters.formatAmountCompact(project.prixUnite),
                        icon: Icons.sell_rounded,
                        color: sectorColor,
                      )),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Funding progress
                  BeogoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Financement',
                                style: GoogleFonts.poppins(
                                    fontSize: 15, fontWeight: FontWeight.bold)),
                            Text('${project.progressPercentage.toStringAsFixed(0)}%',
                                style: GoogleFonts.poppins(
                                    fontSize: 15, fontWeight: FontWeight.bold,
                                    color: AppColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearPercentIndicator(
                          lineHeight: 8,
                          percent: project.progressPercentage / 100,
                          backgroundColor: AppColors.borderLight,
                          progressColor: AppColors.primary,
                          barRadius: const Radius.circular(4),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(AppFormatters.formatAmount(project.montantCollecte),
                                style: GoogleFonts.poppins(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary)),
                            Text('/ ${AppFormatters.formatAmount(project.montantCible)}',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.people_rounded,
                                color: AppColors.textSecondary, size: 14),
                            const SizedBox(width: 4),
                            Text('${project.nombreInvestisseurs} investisseurs',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppColors.textSecondary)),
                            const Spacer(),
                            Text(
                              '${project.unitesDisponibles} unités disponibles',
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  BeogoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('À propos du projet',
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(project.description,
                            style: GoogleFonts.poppins(
                                fontSize: 13, color: AppColors.textSecondary,
                                height: 1.6)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.business_rounded,
                                color: AppColors.textSecondary, size: 16),
                            const SizedBox(width: 6),
                            Text('Promoteur : ${project.promoteur}',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppColors.textSecondary)),
                            if (project.promoteurVerifie) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.verified_rounded,
                                  color: AppColors.success, size: 14),
                            ],
                          ],
                        ),
                        if (project.garantieCapital != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.shield_rounded,
                                  color: AppColors.success, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text('Garantie : ${project.garantieCapital}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12, color: AppColors.success)),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  BeogoButton(
                    label: 'Investir dans ce projet 📈',
                    onPressed: project.unitesDisponibles > 0
                        ? () => context.push('/invest/buy/${project.id}')
                        : null,
                    icon: Icons.trending_up_rounded,
                  ),
                  if (project.unitesDisponibles == 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: Text('Projet entièrement financé',
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ),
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

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({required this.label, required this.value,
      required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
