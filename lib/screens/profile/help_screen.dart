import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  String? _openFaq;

  final _faqs = const [
    {
      'q': 'Comment déposer de l\'argent sur BEOGO ?',
      'a': 'Allez dans Accueil > Déposer. Choisissez votre opérateur Mobile Money (Orange, Moov, Coris), saisissez le montant et votre numéro de téléphone, puis validez avec votre PIN.',
    },
    {
      'q': 'Comment créer un objectif d\'épargne ?',
      'a': 'Allez dans l\'onglet Épargne, puis appuyez sur "Nouvel objectif". Choisissez une catégorie, un nom, un montant cible et une date optionnelle.',
    },
    {
      'q': 'Qu\'est-ce qu\'un SafeLock ?',
      'a': 'Un SafeLock bloque votre argent pour une durée fixe (30 à 365 jours) et vous rapporte des intérêts allant jusqu\'à 10%/an. Votre argent est inaccessible jusqu\'à l\'échéance.',
    },
    {
      'q': 'Comment fonctionne la tontine digitale ?',
      'a': 'La tontine BEOGO digitalise la tontine traditionnelle. Chaque membre cotise régulièrement, et le pot total est versé à un membre à tour de rôle.',
    },
    {
      'q': 'Mes fonds sont-ils sécurisés ?',
      'a': 'Oui. BEOGO utilise le chiffrement de bout en bout pour toutes les transactions. Vos fonds sont protégés par nos partenaires financiers agréés au Burkina Faso.',
    },
    {
      'q': 'Comment fonctionne le programme de parrainage ?',
      'a': 'Partagez votre code de parrainage. Quand un ami s\'inscrit et effectue son premier dépôt avec votre code, vous et votre ami recevez chacun 1 000 FCFA de bonus.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Aide & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Contact options
          Row(
            children: [
              Expanded(
                child: _ContactCard(
                  emoji: '💬',
                  label: 'WhatsApp',
                  sub: '+226 25 00 00 00',
                  color: const Color(0xFF25D366),
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ContactCard(
                  emoji: '📧',
                  label: 'Email',
                  sub: 'support@beogo.bf',
                  color: AppColors.info,
                  onTap: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // FAQ
          Text('Questions fréquentes',
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ..._faqs.map((faq) {
            final isOpen = _openFaq == faq['q'];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isOpen ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border,
                ),
              ),
              child: ExpansionTile(
                title: Text(faq['q']!,
                    style: GoogleFonts.poppins(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                trailing: Icon(
                  isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  color: AppColors.primary,
                ),
                onExpansionChanged: (v) =>
                    setState(() => _openFaq = v ? faq['q'] : null),
                initiallyExpanded: isOpen,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(faq['a']!,
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: AppColors.textSecondary,
                            height: 1.5)),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Text('🇧🇫', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BEOGO — Votre argent, votre avenir',
                          style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.bold,
                              color: AppColors.primary)),
                      Text('Version 1.0.0 • Ouagadougou, Burkina Faso',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String sub;
  final Color color;
  final VoidCallback onTap;
  const _ContactCard({required this.emoji, required this.label,
      required this.sub, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(label, style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.bold, color: color)),
              Text(sub, style: GoogleFonts.poppins(
                  fontSize: 10, color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}
