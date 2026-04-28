import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/beogo_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _darkMode = false;
  String _language = 'fr';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Paramètres'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(title: 'Apparence', children: [
              SwitchListTile(
                value: _darkMode,
                onChanged: (v) => setState(() => _darkMode = v),
                title: Text('Mode sombre', style: GoogleFonts.poppins(fontSize: 14)),
                secondary: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.dark_mode_rounded, color: Colors.indigo, size: 20),
                ),
                activeThumbColor: AppColors.primary,
              ),
            ]),
            const SizedBox(height: 12),
            _Section(title: 'Langue', children: [
              ...AppConstants.languages.map((lang) {
                final isSelected = _language == lang['code'];
                return ListTile(
                  leading: Text(lang['flag']!, style: const TextStyle(fontSize: 22)),
                  title: Text(lang['name']!, style: GoogleFonts.poppins(fontSize: 14)),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppColors.primary, size: 20)
                      : null,
                  onTap: () => setState(() => _language = lang['code']!),
                );
              }),
            ]),
            const SizedBox(height: 12),
            _Section(title: 'Notifications', children: [
              SwitchListTile(
                value: _notifications,
                onChanged: (v) => setState(() => _notifications = v),
                title: Text('Notifications push', style: GoogleFonts.poppins(fontSize: 14)),
                secondary: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.notifications_rounded, color: AppColors.info, size: 20),
                ),
                activeThumbColor: AppColors.primary,
              ),
            ]),
            const SizedBox(height: 12),
            _Section(title: 'Données', children: [
              ListTile(
                leading: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error, size: 20),
                ),
                title: Text('Vider le cache',
                    style: GoogleFonts.poppins(fontSize: 14, color: AppColors.error)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textDisabled),
                onTap: () {},
              ),
            ]),
            const SizedBox(height: 24),
            BeogoButton(
              label: 'Enregistrer les préférences',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Paramètres enregistrés ✅'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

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
            child: Column(children: children),
          ),
        ],
      );
}
