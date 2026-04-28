import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/investment_provider.dart';

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InvestmentProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Mon Portfolio'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/invest'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Investir'),
          ),
        ],
      ),
      body: inv.myInvestments.isEmpty
          ? EmptyState(
              emoji: '📈',
              title: 'Portfolio vide',
              subtitle: 'Investissez dans des projets burkinabè pour commencer',
              buttonLabel: 'Explorer les projets',
              onAction: () => context.go('/invest'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.investOrange, AppColors.investOrangeDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Valeur du portfolio',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8))),
                        Text(AppFormatters.formatAmount(inv.totalCurrentValue),
                            style: GoogleFonts.poppins(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _PortfolioStat(
                                label: 'Investi',
                                value: AppFormatters.formatAmount(inv.totalInvested),
                                icon: Icons.input_rounded,
                              ),
                            ),
                            Container(width: 1, height: 36,
                                color: Colors.white.withValues(alpha: 0.2)),
                            Expanded(
                              child: _PortfolioStat(
                                label: 'Gains',
                                value: '${inv.totalGains >= 0 ? '+' : ''}${AppFormatters.formatAmount(inv.totalGains)}',
                                icon: Icons.trending_up_rounded,
                              ),
                            ),
                            Container(width: 1, height: 36,
                                color: Colors.white.withValues(alpha: 0.2)),
                            Expanded(
                              child: _PortfolioStat(
                                label: 'Rendement',
                                value: AppFormatters.formatPercent(inv.totalReturnPercent),
                                icon: Icons.percent_rounded,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sector Pie
                  if (inv.sectorAllocation.isNotEmpty) ...[
                    SectionHeader(title: 'Répartition par secteur'),
                    const SizedBox(height: 12),
                    Container(
                      height: 200,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: PieChart(
                              PieChartData(
                                sections: inv.sectorAllocation.entries.map((e) {
                                  final color = AppColors.sectorColor(e.key);
                                  return PieChartSectionData(
                                    color: color,
                                    value: e.value,
                                    title: '',
                                    radius: 60,
                                  );
                                }).toList(),
                                sectionsSpace: 2,
                                centerSpaceRadius: 30,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: inv.sectorAllocation.entries.map((e) {
                              final color = AppColors.sectorColor(e.key);
                              final percent = inv.totalInvested > 0
                                  ? (e.value / inv.totalInvested * 100)
                                  : 0.0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                          color: color, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${e.key.substring(0, 1).toUpperCase()}${e.key.substring(1)} ${percent.toStringAsFixed(0)}%',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Investments list
                  SectionHeader(title: 'Mes investissements'),
                  const SizedBox(height: 12),
                  ...inv.myInvestments.map((i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InvestmentPortfolioCard(
                          investment: i,
                          onTap: () {},
                        ),
                      )),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}

class _PortfolioStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _PortfolioStat(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 16),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
      ],
    );
  }
}
