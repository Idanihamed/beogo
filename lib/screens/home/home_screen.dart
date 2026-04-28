import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/account_provider.dart';
import '../../providers/savings_provider.dart';
import '../../providers/investment_provider.dart';
import '../../providers/notification_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _balanceVisible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AccountProvider>().loadAccount();
      context.read<SavingsProvider>().loadSavingsData();
      context.read<InvestmentProvider>().loadProjects();
      context.read<NotificationProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final account = context.watch<AccountProvider>();
    final savings = context.watch<SavingsProvider>();
    final investments = context.watch<InvestmentProvider>();
    final notifications = context.watch<NotificationProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await account.loadAccount();
          await savings.loadSavingsData();
        },
        child: CustomScrollView(
          slivers: [
            // ── AppBar ─────────────────────────────────
            SliverAppBar(
              expandedHeight: 0,
              floating: true,
              elevation: 0,
              backgroundColor: AppColors.surface,
              surfaceTintColor: Colors.transparent,
              centerTitle: false,
              title: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primarySurface,
                      child: Text(
                        auth.user?.initials ?? 'AO',
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour 👋',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        auth.user?.firstName ?? 'Utilisateur',
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined,
                          color: AppColors.textPrimary, size: 26),
                      onPressed: () => context.push('/notifications'),
                    ),
                    if (notifications.hasUnread)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                              color: AppColors.error, shape: BoxShape.circle),
                          child: Center(
                            child: Text(
                              '${notifications.unreadCount}',
                              style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Balance Card ─────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: GestureDetector(
                      onTap: () => context.push('/account'),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: AppColors.cardGradient,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Solde total',
                                  style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: Colors.white.withValues(alpha: 0.8)),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => setState(
                                      () => _balanceVisible = !_balanceVisible),
                                  child: Icon(
                                    _balanceVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: Colors.white.withValues(alpha: 0.8),
                                    size: 18,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    account.account?.accountNumber ?? '',
                                    style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: Colors.white.withValues(alpha: 0.9)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            AmountDisplay(
                              amount: account.account?.balance ?? 0,
                              isVisible: _balanceVisible,
                              fontSize: 32,
                            ),
                            const SizedBox(height: 20),
                            // Sub-balances
                            Row(
                              children: [
                                Expanded(
                                  child: _BalanceItem(
                                    label: 'Disponible',
                                    amount: account.account?.availableBalance ?? 0,
                                    isVisible: _balanceVisible,
                                    icon: Icons.account_balance_wallet_outlined,
                                  ),
                                ),
                                Container(
                                    width: 1,
                                    height: 40,
                                    color: Colors.white.withValues(alpha: 0.2)),
                                Expanded(
                                  child: _BalanceItem(
                                    label: 'Bloqué',
                                    amount: account.account?.lockedBalance ?? 0,
                                    isVisible: _balanceVisible,
                                    icon: Icons.lock_outline_rounded,
                                  ),
                                ),
                                Container(
                                    width: 1,
                                    height: 40,
                                    color: Colors.white.withValues(alpha: 0.2)),
                                Expanded(
                                  child: _BalanceItem(
                                    label: 'Intérêts',
                                    amount: account.account?.totalInterestEarned ?? 0,
                                    isVisible: _balanceVisible,
                                    icon: Icons.percent_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Quick Actions ────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            QuickActionButton(
                              icon: Icons.add_rounded,
                              label: 'Dépôt',
                              onTap: () => context.push('/deposit'),
                              color: AppColors.success,
                            ),
                            QuickActionButton(
                              icon: Icons.remove_rounded,
                              label: 'Retrait',
                              onTap: () => context.push('/withdraw'),
                              color: AppColors.error,
                            ),
                            QuickActionButton(
                              icon: Icons.account_balance_rounded,
                              label: 'Banque',
                              onTap: () => context.push('/bank-accounts'),
                              color: const Color(0xFF1A237E),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            QuickActionButton(
                              icon: Icons.savings_rounded,
                              label: 'Épargner',
                              onTap: () => context.push('/savings'),
                              color: AppColors.primary,
                            ),
                            QuickActionButton(
                              icon: Icons.lock_rounded,
                              label: 'SafeLock',
                              onTap: () => context.push('/safelock'),
                              color: AppColors.info,
                            ),
                            QuickActionButton(
                              icon: Icons.people_rounded,
                              label: 'Tontine',
                              onTap: () => context.push('/tontines'),
                              color: AppColors.secondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Savings Overview ─────────────────────
                  if (savings.activeGoals.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: SectionHeader(
                        title: 'Mes objectifs 🎯',
                        actionLabel: 'Voir tout',
                        onAction: () => context.go('/savings'),
                      ),
                    ),
                    SizedBox(
                      height: 160,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: savings.activeGoals.take(4).length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final goal = savings.activeGoals[i];
                          return SizedBox(
                            width: 220,
                            child: GoalCard(
                              goal: goal,
                              onTap: () =>
                                  context.push('/savings/goal/${goal.id}'),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  // ── Investment Summary ───────────────────
                  if (investments.myInvestments.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: SectionHeader(
                        title: 'Mon portfolio 📈',
                        actionLabel: 'Voir tout',
                        onAction: () => context.push('/invest/portfolio'),
                      ),
                    ),
                    _PortfolioSummaryCard(
                      totalInvested: investments.totalInvested,
                      totalValue: investments.totalCurrentValue,
                      totalGains: investments.totalGains,
                    ),
                  ],

                  // ── Savings Chart ────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                    child: SectionHeader(title: 'Évolution épargne'),
                  ),
                  _SavingsChart(),

                  // ── Recent Transactions ──────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                    child: SectionHeader(
                      title: 'Transactions récentes',
                      actionLabel: 'Voir tout',
                      onAction: () => context.push('/transactions'),
                    ),
                  ),
                  if (account.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: account.transactions
                            .take(5)
                            .map((t) => TransactionTile(
                                  transaction: t,
                                  onTap: () {},
                                ))
                            .toList(),
                      ),
                    ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────
class _BalanceItem extends StatelessWidget {
  final String label;
  final double amount;
  final bool isVisible;
  final IconData icon;

  const _BalanceItem({
    required this.label,
    required this.amount,
    required this.isVisible,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 16),
        const SizedBox(height: 4),
        isVisible
            ? Text(
                AppFormatters.formatAmountCompact(amount),
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              )
            : Text('••••',
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
        Text(
          label,
          style: GoogleFonts.poppins(
              fontSize: 10, color: Colors.white.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}

class _PortfolioSummaryCard extends StatelessWidget {
  final double totalInvested;
  final double totalValue;
  final double totalGains;

  const _PortfolioSummaryCard({
    required this.totalInvested,
    required this.totalValue,
    required this.totalGains,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = totalGains >= 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Investi',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textSecondary)),
                  Text(AppFormatters.formatAmount(totalInvested),
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary)),
                ],
              ),
            ),
            Container(width: 1, height: 36, color: AppColors.borderLight),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Valeur actuelle',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.textSecondary)),
                    Text(AppFormatters.formatAmount(totalValue),
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: (isProfit ? AppColors.success : AppColors.error)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Icon(
                    isProfit
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: isProfit ? AppColors.success : AppColors.error,
                    size: 18,
                  ),
                  Text(
                    AppFormatters.formatAmount(totalGains.abs()),
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color:
                            isProfit ? AppColors.success : AppColors.error),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingsChart extends StatelessWidget {
  final List<double> data = const [
    45000, 62000, 38000, 75000, 55000, 90000
  ];
  final List<String> months = const ['Nov', 'Déc', 'Jan', 'Fév', 'Mar', 'Avr'];

  const _SavingsChart();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 180,
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2))
          ],
        ),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                  AppFormatters.formatAmountCompact(rod.toY * 1000),
                  GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11),
                ),
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      months[value.toInt()],
                      style: GoogleFonts.poppins(
                          fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
            gridData: FlGridData(
              horizontalInterval: 25,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => const FlLine(
                  color: AppColors.borderLight, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            barGroups: data.asMap().entries.map((entry) {
              final isLast = entry.key == data.length - 1;
              return BarChartGroupData(
                x: entry.key,
                barRods: [
                  BarChartRodData(
                    toY: entry.value / 1000,
                    color: isLast ? AppColors.primary : AppColors.primaryLight.withValues(alpha: 0.5),
                    width: 20,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6)),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
