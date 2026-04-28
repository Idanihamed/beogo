import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/tontine_provider.dart';
import '../../models/tontine_model.dart';

class JoinTontineScreen extends StatefulWidget {
  const JoinTontineScreen({super.key});

  @override
  State<JoinTontineScreen> createState() => _JoinTontineScreenState();
}

class _JoinTontineScreenState extends State<JoinTontineScreen> {
  final _codeCtrl = TextEditingController();
  TontineModel? _found;
  bool _loading = false;

  Future<void> _search() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final prov = context.read<TontineProvider>();
    final result = prov.findByCode(_codeCtrl.text.trim().toUpperCase());
    setState(() {
      _found = result;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TontineProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Rejoindre une Tontine'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Text('🔗', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Code d\'invitation',
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text(
                          'Demandez le code de la tontine à un membre ou à l\'organisateur.',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            BeogoTextField(
              label: 'Code de la tontine',
              hint: 'Ex: KOOM2024',
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              prefixIcon: Icons.qr_code_rounded,
              onChanged: (_) => setState(() => _found = null),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                  label: const Text('Scanner un QR code'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            BeogoButton(
              label: 'Rechercher',
              onPressed: _codeCtrl.text.length >= 4 ? _search : null,
              isLoading: _loading,
            ),

            // Result
            if (_found != null) ...[
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('🤝', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_found!.name,
                                  style: GoogleFonts.poppins(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                              Text(
                                '${_found!.currentMembers}/${_found!.maxMembers} membres',
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _DetailRow('Cotisation', '${_found!.contributionAmount.toStringAsFixed(0)} FCFA'),
                    _DetailRow('Fréquence', _freq(_found!.contributionFrequency)),
                    _DetailRow('Membres', '${_found!.currentMembers}/${_found!.maxMembers}'),
                    _DetailRow('Statut', _found!.isPrivate ? '🔒 Privée' : '🌐 Publique'),
                    const SizedBox(height: 16),
                    BeogoButton(
                      label: 'Rejoindre cette tontine',
                      onPressed: () async {
                        final ok = await prov.joinTontine(tontineId: _found!.id);
                        if (!context.mounted) return;
                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Vous avez rejoint la tontine ! 🎉'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                          context.pop();
                        }
                      },
                      isLoading: prov.isLoading,
                      backgroundColor: AppColors.secondaryDark,
                    ),
                  ],
                ),
              ),
            ] else if (!_loading && _codeCtrl.text.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Center(
                child: Icon(Icons.search_off_rounded,
                    color: AppColors.textDisabled, size: 48),
              ),
              Center(
                child: Text('Aucune tontine trouvée avec ce code',
                    style: GoogleFonts.poppins(
                        color: AppColors.textSecondary, fontSize: 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _freq(TontineFrequency f) {
    switch (f) {
      case TontineFrequency.daily: return 'Quotidienne';
      case TontineFrequency.biweekly: return 'Bimensuelle';
      case TontineFrequency.weekly: return 'Hebdomadaire';
      case TontineFrequency.monthly: return 'Mensuelle';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.poppins(
              fontSize: 12, color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: GoogleFonts.poppins(
              fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
