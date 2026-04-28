import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../models/bank_account_model.dart';
import '../../providers/bank_account_provider.dart';

class BankAccountsScreen extends StatefulWidget {
  const BankAccountsScreen({super.key});

  @override
  State<BankAccountsScreen> createState() => _BankAccountsScreenState();
}

class _BankAccountsScreenState extends State<BankAccountsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BankAccountProvider>().loadBankAccounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankAccountProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Mes comptes bancaires',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded,
                color: AppColors.textSecondary),
            onPressed: () => _showInfoSheet(context),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : provider.accounts.isEmpty
              ? EmptyState(
                  emoji: '🏦',
                  title: 'Aucun compte bancaire',
                  subtitle:
                      'Liez votre compte bancaire pour effectuer des virements',
                  buttonLabel: 'Ajouter un compte',
                  onAction: () => context.push('/bank-accounts/add'),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => provider.loadBankAccounts(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Header info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1A237E), Color(0xFF283593)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child:
                                    Text('🏦', style: TextStyle(fontSize: 24)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${provider.accounts.length} compte${provider.accounts.length > 1 ? 's' : ''} lié${provider.accounts.length > 1 ? 's' : ''}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white),
                                  ),
                                  Text(
                                    '${provider.verifiedAccounts.length} vérifié${provider.verifiedAccounts.length > 1 ? 's' : ''}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.white
                                            .withValues(alpha: 0.8)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Accounts list
                      ...provider.accounts.map((account) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _BankAccountCard(
                              account: account,
                              onTap: () =>
                                  _showAccountActions(context, account),
                            ),
                          )),

                      const SizedBox(height: 16),
                      BeogoButton.outlined(
                        label: 'Ajouter un compte bancaire',
                        onPressed: () => context.push('/bank-accounts/add'),
                        icon: Icons.add_rounded,
                      ),
                      const SizedBox(height: 24),

                      // Transfer CTA
                      if (provider.verifiedAccounts.isNotEmpty)
                        BeogoButton(
                          label: 'Effectuer un virement',
                          onPressed: () => context.push('/bank-transfer'),
                          icon: Icons.swap_horiz_rounded,
                        ),
                    ],
                  ),
                ),
    );
  }

  void _showAccountActions(BuildContext context, BankAccountModel account) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(account.bankName,
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(account.maskedAccountNumber,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            if (!account.isDefault)
              ListTile(
                leading: const Icon(Icons.star_outline_rounded,
                    color: AppColors.secondary),
                title: Text('Définir par défaut',
                    style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () {
                  context
                      .read<BankAccountProvider>()
                      .setDefaultBankAccount(account.id);
                  Navigator.pop(ctx);
                },
              ),
            if (account.isVerified)
              ListTile(
                leading: const Icon(Icons.swap_horiz_rounded,
                    color: AppColors.primary),
                title: Text('Faire un virement',
                    style: GoogleFonts.poppins(fontSize: 14)),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/bank-transfer');
                },
              ),
            ListTile(
              leading:
                  const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              title: Text('Supprimer',
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: AppColors.error)),
              onTap: () async {
                Navigator.pop(ctx);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text('Supprimer le compte ?',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                    content: Text(
                        'Le compte ${account.bankName} sera définitivement supprimé.',
                        style: GoogleFonts.poppins(fontSize: 14)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: Text('Supprimer',
                            style: GoogleFonts.poppins(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  context
                      .read<BankAccountProvider>()
                      .removeBankAccount(account.id);
                }
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('À propos des virements',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _InfoRow(
              icon: Icons.schedule_rounded,
              title: 'Délai de traitement',
              subtitle: '24 à 48 heures ouvrées',
            ),
            _InfoRow(
              icon: Icons.payments_outlined,
              title: 'Frais de virement',
              subtitle: '500 FCFA par opération',
            ),
            _InfoRow(
              icon: Icons.verified_outlined,
              title: 'Vérification',
              subtitle:
                  'Votre compte est vérifié automatiquement sous 24h',
            ),
            _InfoRow(
              icon: Icons.security_rounded,
              title: 'Sécurité',
              subtitle:
                  'Toutes les transactions sont sécurisées et traçables',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─── Bank Account Card Widget ─────────────────────────────
class _BankAccountCard extends StatelessWidget {
  final BankAccountModel account;
  final VoidCallback? onTap;

  const _BankAccountCard({required this.account, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _parseHexColor(account.bankColor);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: account.isDefault
              ? Border.all(color: AppColors.primary, width: 2)
              : Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Bank logo
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(account.bankLogo,
                        style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              account.bankName,
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (account.isDefault) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text('Par défaut',
                                  style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        account.maskedAccountNumber,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                // Status
                _StatusChip(account: account),
              ],
            ),
            if (account.rib != null) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_outlined,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('RIB : ',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.textSecondary)),
                    Expanded(
                      child: Text(
                        account.rib!,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                            letterSpacing: 0.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  account.accountHolderName,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _parseHexColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 7) buffer.write('FF');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}

class _StatusChip extends StatelessWidget {
  final BankAccountModel account;
  const _StatusChip({required this.account});

  @override
  Widget build(BuildContext context) {
    Color c;
    IconData icon;
    if (account.isVerified && account.isActive) {
      c = AppColors.success;
      icon = Icons.verified_rounded;
    } else if (account.isPending) {
      c = AppColors.warning;
      icon = Icons.hourglass_top_rounded;
    } else {
      c = AppColors.error;
      icon = Icons.error_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: 4),
          Text(
            account.statusLabel,
            style: GoogleFonts.poppins(
                fontSize: 10, fontWeight: FontWeight.w600, color: c),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _InfoRow(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.poppins(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
