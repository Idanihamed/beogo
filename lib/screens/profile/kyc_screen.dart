import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  int _step = 1;
  final _idNumberCtrl = TextEditingController();
  String _idType = 'cni';
  bool _frontUploaded = false;
  bool _backUploaded = false;
  bool _selfieUploaded = false;

  @override
  void dispose() {
    _idNumberCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: _step == 1 ? () => context.pop() : () => setState(() => _step--),
        ),
        title: const Text('Vérification KYC'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: _step / 3,
            backgroundColor: AppColors.borderLight,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 4,
          ),
        ),
      ),
      body: _step == 3
          ? _buildSuccess()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step indicator
                  Row(
                    children: List.generate(3, (i) {
                      final done = i + 1 < _step;
                      final current = i + 1 == _step;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: done || current
                                      ? AppColors.primary
                                      : AppColors.borderLight,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: done
                                      ? const Icon(Icons.check_rounded,
                                          color: Colors.white, size: 14)
                                      : Text('${i + 1}',
                                          style: GoogleFonts.poppins(
                                              fontSize: 12, fontWeight: FontWeight.bold,
                                              color: current ? Colors.white : AppColors.textDisabled)),
                                ),
                              ),
                              if (i < 2)
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: done ? AppColors.primary : AppColors.borderLight,
                                    margin: const EdgeInsets.only(left: 6),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  if (_step == 1) ...[
                    Text('Type de pièce d\'identité',
                        style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...{
                      'cni': '🪪 Carte Nationale d\'identité',
                      'passport': '📘 Passeport',
                      'permis': '🚗 Permis de conduire',
                    }.entries.map((e) {
                      final isSelected = _idType == e.key;
                      return GestureDetector(
                        onTap: () => setState(() => _idType = e.key),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primarySurface
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(e.value, style: GoogleFonts.poppins(fontSize: 14)),
                              const Spacer(),
                              if (isSelected)
                                const Icon(Icons.check_circle_rounded,
                                    color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    BeogoTextField(
                      label: 'Numéro de la pièce',
                      hint: 'Ex: BF123456789',
                      controller: _idNumberCtrl,
                      textCapitalization: TextCapitalization.characters,
                    ),
                    const SizedBox(height: 24),
                    BeogoButton(
                      label: 'Continuer',
                      onPressed: _idNumberCtrl.text.isNotEmpty
                          ? () => setState(() => _step = 2)
                          : null,
                    ),
                  ] else ...[
                    Text('Documents requis',
                        style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Prenez des photos claires de vos documents',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 20),
                    _UploadCard(
                      title: 'Recto de la pièce',
                      icon: '📄',
                      uploaded: _frontUploaded,
                      onTap: () => setState(() => _frontUploaded = true),
                    ),
                    const SizedBox(height: 12),
                    _UploadCard(
                      title: 'Verso de la pièce',
                      icon: '📄',
                      uploaded: _backUploaded,
                      onTap: () => setState(() => _backUploaded = true),
                    ),
                    const SizedBox(height: 12),
                    _UploadCard(
                      title: 'Selfie avec la pièce',
                      icon: '🤳',
                      uploaded: _selfieUploaded,
                      onTap: () => setState(() => _selfieUploaded = true),
                    ),
                    const SizedBox(height: 24),
                    BeogoButton(
                      label: 'Soumettre pour vérification',
                      onPressed: _frontUploaded && _backUploaded && _selfieUploaded
                          ? () => setState(() => _step = 3)
                          : null,
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSuccess() => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('⏳', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 24),
            Text('Vérification en cours',
                style: GoogleFonts.poppins(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'Vos documents ont été soumis. La vérification prend 24-48h.',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            BeogoButton(
              label: 'Retour au profil',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      );
}

class _UploadCard extends StatelessWidget {
  final String title;
  final String icon;
  final bool uploaded;
  final VoidCallback onTap;
  const _UploadCard(
      {required this.title, required this.icon, required this.uploaded, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: uploaded ? AppColors.primarySurface : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: uploaded ? AppColors.primary : AppColors.border,
              width: uploaded ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(uploaded ? 'Document chargé ✅' : 'Appuyez pour charger',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: uploaded ? AppColors.success : AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(
                uploaded ? Icons.check_circle_rounded : Icons.upload_rounded,
                color: uploaded ? AppColors.success : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      );
}
