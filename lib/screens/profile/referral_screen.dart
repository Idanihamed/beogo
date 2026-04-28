import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../providers/auth_provider.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final code = auth.currentUser?.referralCode ?? 'BEOGO2024';
    final referred = auth.currentUser?.referredCount ?? 3;
    final earned = referred * AppConstants.referralBonus;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Programme de parrainage'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('🎁', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  Text('Parrainez vos amis',
                      style: GoogleFonts.poppins(
                          fontSize: 22, fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(
                    'Gagnez ${AppFormatters.formatAmount(AppConstants.referralBonus)} pour chaque ami parrainé',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: Colors.white.withValues(alpha: 0.9)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Stats
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    label: 'Filleuls',
                    value: '$referred',
                    icon: Icons.people_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBox(
                    label: 'Gains totaux',
                    value: AppFormatters.formatAmount(earned),
                    icon: Icons.payments_rounded,
                    highlight: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Code display
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.3), width: 2),
              ),
              child: Column(
                children: [
                  Text('Mon code de parrainage',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 10),
                  Text(code,
                      style: GoogleFonts.poppins(
                          fontSize: 28, fontWeight: FontWeight.bold,
                          color: AppColors.secondaryDark,
                          letterSpacing: 4)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: BeogoButton.outlined(
                          label: 'Copier',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Code copié !')),
                            );
                          },
                          icon: Icons.copy_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BeogoButton(
                          label: 'Partager',
                          onPressed: () {},
                          icon: Icons.share_rounded,
                          backgroundColor: AppColors.secondaryDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Steps
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Comment ça marche ?',
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _Step(
                      number: '1',
                      emoji: '📤',
                      title: 'Partagez votre code',
                      sub: 'Envoyez votre code à vos amis'),
                  _Step(
                      number: '2',
                      emoji: '📱',
                      title: 'Ils s\'inscrivent',
                      sub: 'Votre ami crée son compte avec votre code'),
                  _Step(
                      number: '3',
                      emoji: '💰',
                      title: 'Vous gagnez tous les deux',
                      sub:
                          '${AppFormatters.formatAmount(AppConstants.referralBonus)} pour vous, ${AppFormatters.formatAmount(AppConstants.referredBonus)} pour votre ami'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;
  const _StatBox(
      {required this.label, required this.value, required this.icon, this.highlight = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlight ? AppColors.secondarySurface : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: highlight
                  ? AppColors.secondary.withValues(alpha: 0.3)
                  : AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: highlight ? AppColors.secondaryDark : AppColors.primary,
                size: 22),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.bold,
                    color: highlight ? AppColors.secondaryDark : AppColors.textPrimary),
                textAlign: TextAlign.center),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      );
}

class _Step extends StatelessWidget {
  final String number;
  final String emoji;
  final String title;
  final String sub;
  const _Step(
      {required this.number, required this.emoji, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(sub,
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      );
}
