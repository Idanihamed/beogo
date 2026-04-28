import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/investment_provider.dart';

class ProjectsListScreen extends StatefulWidget {
  const ProjectsListScreen({super.key});

  @override
  State<ProjectsListScreen> createState() => _ProjectsListScreenState();
}

class _ProjectsListScreenState extends State<ProjectsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvestmentProvider>().loadProjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InvestmentProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 170,
            pinned: true,
            backgroundColor: AppColors.investOrange,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.investOrange, AppColors.investOrangeDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Investissements 📈',
                            style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text(
                          'Soutenez l\'économie burkinabè • 5-35% de rendement',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85)),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _QuickStat('${inv.projects.length}', 'Projets', Icons.business_rounded),
                            const SizedBox(width: 24),
                            _QuickStat(
                              AppFormatters.formatAmountCompact(inv.totalInvested),
                              'Mon portfolio',
                              Icons.account_balance_wallet_rounded,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.pie_chart_rounded, color: Colors.white),
                onPressed: () => context.push('/invest/portfolio'),
                tooltip: 'Mon portfolio',
              ),
            ],
          ),
          // Filter bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _FilterDelegate(
              child: Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _FilterChips(inv: inv),
              ),
            ),
          ),
        ],
        body: inv.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.investOrange))
            : inv.projects.isEmpty
                ? const EmptyState(
                    emoji: '🔍',
                    title: 'Aucun projet trouvé',
                    subtitle: 'Essayez d\'autres filtres',
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                      mainAxisExtent: 280,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: inv.projects.length,
                    itemBuilder: (_, i) {
                      final p = inv.projects[i];
                      return InvestmentProjectCard(
                        project: p,
                        onTap: () =>
                            context.push('/invest/project/${p.id}'),
                      );
                    },
                  ),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const _QuickStat(this.value, this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 16),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.75))),
          ],
        ),
      ],
    );
  }
}

class _FilterChips extends StatelessWidget {
  final InvestmentProvider inv;
  const _FilterChips({required this.inv});

  @override
  Widget build(BuildContext context) {
    final sectors = [
      {'id': 'all', 'label': 'Tout'},
      {'id': 'agriculture', 'label': '🌾 Agri'},
      {'id': 'btp', 'label': '🏗️ BTP'},
      {'id': 'pme', 'label': '🏪 PME'},
      {'id': 'tech', 'label': '💻 Tech'},
      {'id': 'sante', 'label': '⚕️ Santé'},
      {'id': 'energie', 'label': '⚡ Énergie'},
    ];

    final risks = [
      {'id': 'all', 'label': 'Tous risques'},
      {'id': 'faible', 'label': '🟢 Faible risque'},
      {'id': 'modere', 'label': '🟡 Moins risqué'},
      {'id': 'fort', 'label': '🔴 À risque (Fort)'},
    ];

    return Column(
      children: [
        SizedBox(
          height: 35,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: sectors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final s = sectors[i];
              // Assuming inv has a getter for current filter, if not we compare with a state. 
              // Since it's stateless here we just do a rough check or add a small bug that i == 0 is always selected if we don't have the getter. Let's fix that.
              return FilterChip(
                label: Text(s['label']!),
                selected: inv.currentSectorFilter == s['id'],
                onSelected: (_) => inv.setFilterSector(s['id']!),
                selectedColor: AppColors.investOrange.withValues(alpha: 0.15),
                checkmarkColor: AppColors.investOrange,
                padding: EdgeInsets.zero,
                labelStyle: GoogleFonts.poppins(fontSize: 12),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 35,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: risks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final r = risks[i];
              return FilterChip(
                label: Text(r['label']!),
                selected: inv.currentRiskFilter == r['id'],
                onSelected: (_) => inv.setFilterRisk(r['id']!),
                selectedColor: AppColors.investOrange.withValues(alpha: 0.15),
                checkmarkColor: AppColors.investOrange,
                padding: EdgeInsets.zero,
                labelStyle: GoogleFonts.poppins(fontSize: 12),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  const _FilterDelegate({required this.child});

  @override
  Widget build(BuildContext _, double __, bool ___) => child;

  @override
  double get maxExtent => 98;

  @override
  double get minExtent => 98;

  @override
  bool shouldRebuild(covariant _FilterDelegate old) => old.child != child;
}
