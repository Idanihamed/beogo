import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/account_provider.dart';

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();
    final acc = account.account;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Mon compte'),
      ),
      body: acc == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Main balance card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppColors.cardGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text('Solde total',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.8))),
                        const SizedBox(height: 4),
                        Text(AppFormatters.formatAmount(acc.balance),
                            style: GoogleFonts.poppins(
                                fontSize: 32, fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _BalanceTile(
                              label: 'Disponible',
                              value: AppFormatters.formatAmountCompact(acc.availableBalance),
                              icon: Icons.account_balance_wallet_rounded,
                            ),
                            _BalanceTile(
                              label: 'Bloqué',
                              value: AppFormatters.formatAmountCompact(acc.lockedBalance),
                              icon: Icons.lock_rounded,
                            ),
                            _BalanceTile(
                              label: 'Gains',
                              value: AppFormatters.formatAmountCompact(acc.totalInterestEarned),
                              icon: Icons.trending_up_rounded,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_rounded,
                          label: 'Déposer',
                          color: AppColors.primary,
                          onTap: () => context.push('/deposit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.remove_rounded,
                          label: 'Retirer',
                          color: AppColors.info,
                          onTap: () => context.push('/withdraw'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Transférer',
                          color: AppColors.secondary,
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Account info
                  BeogoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Informations du compte',
                            style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        _Info('Numéro de compte', acc.accountNumber,
                            copyable: true),
                        _Info('Type de compte', acc.accountType.name),
                        _Info('Devise', '${acc.currency} (FCFA)'),
                        _Info('Statut', acc.status.name),
                        if (acc.lastTransactionAt != null)
                          _Info('Dernière transaction',
                              AppFormatters.formatDateTime(acc.lastTransactionAt!)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Statement button
                  BeogoButton.outlined(
                    label: '📄  Télécharger un relevé',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Relevé en cours de génération...'),
                        ),
                      );
                    },
                    icon: Icons.download_rounded,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}

class _BalanceTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _BalanceTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.7), size: 18),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.bold,
                  color: Colors.white)),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
        ],
      );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      );
}

class _Info extends StatelessWidget {
  final String label;
  final String value;
  final bool copyable;
  const _Info(this.label, this.value, {this.copyable = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.textSecondary)),
            const Spacer(),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w600)),
            if (copyable) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Numéro copié !'),
                        duration: Duration(seconds: 1)),
                  );
                },
                child: const Icon(Icons.copy_rounded,
                    size: 14, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      );
}
