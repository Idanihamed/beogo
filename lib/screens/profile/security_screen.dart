import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_button.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _biometricEnabled = false;
  bool _transactionNotif = true;
  bool _loginAlert = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('PIN & Sécurité'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PIN Section
            _SectionCard(
              title: 'Code PIN',
              items: [
                _OptionTile(
                  icon: Icons.lock_reset_rounded,
                  label: 'Changer le PIN',
                  color: AppColors.primary,
                  onTap: () => context.push('/setup-pin'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Biométrie',
              items: [
                SwitchListTile(
                  value: _biometricEnabled,
                  onChanged: (v) => setState(() => _biometricEnabled = v),
                  title: Text('Déverrouillage biométrique',
                      style: GoogleFonts.poppins(fontSize: 14)),
                  subtitle: Text('Empreinte digitale / Face ID',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.textSecondary)),
                  secondary: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.fingerprint_rounded,
                        color: AppColors.primary, size: 20),
                  ),
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Alertes de sécurité',
              items: [
                SwitchListTile(
                  value: _transactionNotif,
                  onChanged: (v) => setState(() => _transactionNotif = v),
                  title: Text('Alertes transactions',
                      style: GoogleFonts.poppins(fontSize: 14)),
                  secondary: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.notifications_rounded,
                        color: AppColors.info, size: 20),
                  ),
                  activeThumbColor: AppColors.primary,
                ),
                const Divider(height: 1, indent: 52),
                SwitchListTile(
                  value: _loginAlert,
                  onChanged: (v) => setState(() => _loginAlert = v),
                  title: Text('Alerte connexion',
                      style: GoogleFonts.poppins(fontSize: 14)),
                  secondary: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.login_rounded,
                        color: AppColors.warning, size: 20),
                  ),
                  activeThumbColor: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                  const SizedBox(height: 8),
                  Text('Zone de danger',
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.bold,
                          color: AppColors.error)),
                  const SizedBox(height: 4),
                  Text('Ces actions sont irréversibles.',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  BeogoButton.destructive(
                    label: 'Désactiver le compte',
                    onPressed: () {},
                    icon: Icons.block_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _SectionCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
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
            child: Column(children: items),
          ),
        ],
      );
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _OptionTile(
      {required this.icon, required this.label, required this.color, required this.onTap});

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
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled),
        onTap: onTap,
      );
}
