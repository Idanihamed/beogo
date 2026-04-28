import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/account_provider.dart';
import '../../providers/notification_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final account = context.watch<AccountProvider>();
    final notif = context.watch<NotificationProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            title: const Text('Mon profil'),
            backgroundColor: AppColors.primary,
            actions: [
              IconButton(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_outlined, color: Colors.white),
                    if (notif.unreadCount > 0)
                      Positioned(
                        top: -4, right: -4,
                        child: Container(
                          width: 16, height: 16,
                          decoration: const BoxDecoration(
                              color: AppColors.error, shape: BoxShape.circle),
                          child: Center(
                            child: Text('${notif.unreadCount}',
                                style: GoogleFonts.poppins(
                                    fontSize: 9, color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ),
                  ],
                ),
                onPressed: () => context.push('/notifications'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.cardGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            user?.firstName != null && user!.firstName.isNotEmpty
                                ? user.firstName[0].toUpperCase()
                                : 'U',
                            style: GoogleFonts.poppins(
                                fontSize: 32, fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                user != null
                                    ? '${user.firstName} ${user.lastName}'
                                    : 'Utilisateur',
                                style: GoogleFonts.poppins(
                                    fontSize: 18, fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                              Text(
                                AppFormatters.maskAccountNumber(
                                    account.account?.accountNumber ?? 'BF00000'),
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white.withValues(alpha: 0.8)),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  StatusBadge(
                                    label: user?.kycStatus == 'verified'
                                        ? '✅ Vérifié'
                                        : '⚠️ KYC requis',
                                    color: user?.kycStatus == 'verified'
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.white),
                          onPressed: () => context.push('/profile/edit'),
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
                children: [
                  // Balance summary
                  BeogoCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _BalanceStat(
                          label: 'Épargne totale',
                          value: AppFormatters.formatAmountCompact(
                              account.account?.balance ?? 0),
                          icon: '💰',
                        ),
                        _BalanceStat(
                          label: 'Gains perçus',
                          value: AppFormatters.formatAmountCompact(
                              account.account?.totalInterestEarned ?? 0),
                          icon: '📈',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MenuSection(
                    title: 'Mon compte',
                    items: [
                      _MenuItem(
                          icon: Icons.person_rounded,
                          label: 'Modifier le profil',
                          color: AppColors.primary,
                          onTap: () => context.push('/profile/edit')),
                      _MenuItem(
                          icon: Icons.credit_card_rounded,
                          label: 'Mes Cartes',
                          color: const Color(0xFF1A237E),
                          onTap: () => context.push('/cards')),
                      _MenuItem(
                          icon: Icons.verified_user_rounded,
                          label: 'Vérification KYC',
                          color: AppColors.warning,
                          trailing: user?.kycStatus == 'verified'
                              ? '✅ Vérifié'
                              : 'Requis',
                          onTap: () => context.push('/profile/kyc')),
                      _MenuItem(
                          icon: Icons.account_balance_wallet_rounded,
                          label: 'Détails du compte',
                          color: AppColors.info,
                          onTap: () => context.push('/account')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MenuSection(
                    title: 'Sécurité',
                    items: [
                      _MenuItem(
                          icon: Icons.lock_rounded,
                          label: 'PIN & Sécurité',
                          color: AppColors.error,
                          onTap: () => context.push('/profile/security')),
                      _MenuItem(
                          icon: Icons.fingerprint_rounded,
                          label: 'Biométrie',
                          color: AppColors.primary,
                          onTap: () => context.push('/profile/security')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MenuSection(
                    title: 'Avantages',
                    items: [
                      _MenuItem(
                          icon: Icons.card_giftcard_rounded,
                          label: 'Parrainage',
                          color: AppColors.secondary,
                          trailing: '1 000 FCFA/filleul',
                          onTap: () => context.push('/profile/referral')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MenuSection(
                    title: 'Préférences',
                    items: [
                      _MenuItem(
                          icon: Icons.settings_rounded,
                          label: 'Paramètres',
                          color: AppColors.textSecondary,
                          onTap: () => context.push('/profile/settings')),
                      _MenuItem(
                          icon: Icons.help_outline_rounded,
                          label: 'Aide & Support',
                          color: AppColors.info,
                          onTap: () => context.push('/profile/help')),
                      _MenuItem(
                          icon: Icons.info_outline_rounded,
                          label: 'À propos de BEOGO',
                          color: AppColors.textSecondary,
                          onTap: () {}),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.logout_rounded,
                            color: AppColors.error, size: 18),
                      ),
                      title: Text('Déconnexion',
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.w600,
                              color: AppColors.error)),
                      onTap: () async {
                        await auth.logout();
                        if (context.mounted) context.go('/login');
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text('BEOGO v1.0.0 • Made in Burkina Faso 🇧🇫',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textDisabled)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  const _BalanceStat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.bold)),
          Text(label,
              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
        ],
      );
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary, letterSpacing: 0.5)),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: items.asMap().entries.map((e) {
                final isLast = e.key == items.length - 1;
                return Column(
                  children: [
                    e.value,
                    if (!isLast)
                      const Divider(
                          height: 1, indent: 52, color: AppColors.borderLight),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.color,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Text(label,
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(trailing!,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textDisabled, size: 20),
          ],
        ),
        onTap: onTap,
      );
}
