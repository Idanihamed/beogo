import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/tontine_provider.dart';
import '../../models/tontine_model.dart';

class CreateTontineScreen extends StatefulWidget {
  const CreateTontineScreen({super.key});

  @override
  State<CreateTontineScreen> createState() => _CreateTontineScreenState();
}

class _CreateTontineScreenState extends State<CreateTontineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _maxMembersCtrl = TextEditingController(text: '10');
  TontineFrequency _frequency = TontineFrequency.monthly;
  bool _isPrivate = false;
  bool _requireKyc = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _amountCtrl.dispose();
    _maxMembersCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    final prov = context.read<TontineProvider>();
    final amount =
        double.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
    final maxMembers = int.tryParse(_maxMembersCtrl.text) ?? 10;

    final ok = await prov.createTontine(
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      contributionAmount: amount,
      frequency: _frequency,
      maxMembers: maxMembers,
      isPrivate: _isPrivate,
      requireKyc: _requireKyc,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tontine "${_nameCtrl.text}" créée ! 🤝'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    }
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
        title: const Text('Créer une Tontine'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BeogoTextField(
                label: 'Nom de la tontine',
                hint: 'Ex: Tontine des amis, Groupe Koom...',
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null,
              ),
              const SizedBox(height: 16),
              BeogoTextField(
                label: 'Description (optionnel)',
                hint: 'But de la tontine...',
                controller: _descCtrl,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              AmountTextField(
                controller: _amountCtrl,
                label: 'Cotisation par membre',
                validator: (v) {
                  final a = double.tryParse(v?.replaceAll(RegExp(r'[^\d]'), '') ?? '') ?? 0;
                  return a < 500 ? 'Minimum 500 FCFA' : null;
                },
              ),
              const SizedBox(height: 16),
              BeogoTextField(
                label: 'Nombre max de membres',
                hint: '10',
                controller: _maxMembersCtrl,
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '') ?? 0;
                  return n < 2 ? 'Minimum 2 membres' : null;
                },
              ),
              const SizedBox(height: 20),

              Text('Fréquence des cotisations',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              Row(
                children: TontineFrequency.values.map((f) {
                  final isSelected = _frequency == f;
                  final labels = {
                    TontineFrequency.daily: '📅\nQuotidien',
                    TontineFrequency.biweekly: '📆\nBimensuel',
                    TontineFrequency.weekly: '🗓️\nHebdo',
                    TontineFrequency.monthly: '📊\nMensuel',
                  };
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _frequency = f),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.secondary.withValues(alpha: 0.15)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          labels[f]!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? AppColors.secondaryDark
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Options
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Options',
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: _isPrivate,
                      onChanged: (v) => setState(() => _isPrivate = v),
                      title: Text('Tontine privée',
                          style: GoogleFonts.poppins(fontSize: 13)),
                      subtitle: Text('Accès par invitation uniquement',
                          style: GoogleFonts.poppins(fontSize: 11)),
                      activeThumbColor: AppColors.secondary,
                      contentPadding: EdgeInsets.zero,
                    ),
                    const Divider(height: 4),
                    SwitchListTile(
                      value: _requireKyc,
                      onChanged: (v) => setState(() => _requireKyc = v),
                      title: Text('KYC obligatoire',
                          style: GoogleFonts.poppins(fontSize: 13)),
                      subtitle: Text('Membres vérifiés uniquement',
                          style: GoogleFonts.poppins(fontSize: 11)),
                      activeThumbColor: AppColors.secondary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              BeogoButton(
                label: 'Créer la tontine 🤝',
                onPressed: _create,
                isLoading: prov.isLoading,
                backgroundColor: AppColors.secondaryDark,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
