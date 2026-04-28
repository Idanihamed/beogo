import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card_model.dart';
import '../../providers/card_provider.dart';

class CardDetailScreen extends StatefulWidget {
  final String cardId;
  const CardDetailScreen({super.key, required this.cardId});

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  bool _showNumber = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CardProvider>();
    final card = provider.cards.where((c) => c.id == widget.cardId).firstOrNull;

    if (card == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Carte introuvable')),
        body: const Center(child: Text('Cette carte n\'existe pas.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Détails de la carte',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (!card.isExpired)
            PopupMenuButton<String>(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (val) async {
                if (val == 'block') {
                  await _confirmToggleBlock(context, provider, card);
                } else if (val == 'delete') {
                  await _confirmDelete(context, provider, card);
                } else if (val == 'default') {
                  await provider.setDefaultCard(card.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Carte définie par défaut ✅')),
                    );
                  }
                }
              },
              itemBuilder: (_) => [
                if (!card.isDefault && card.isActive)
                  PopupMenuItem(
                    value: 'default',
                    child: Row(children: [
                      const Icon(Icons.star_rounded, color: AppColors.secondary, size: 18),
                      const SizedBox(width: 8),
                      Text('Définir par défaut', style: GoogleFonts.poppins(fontSize: 13)),
                    ]),
                  ),
                PopupMenuItem(
                  value: 'block',
                  child: Row(children: [
                    Icon(
                      card.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded,
                      color: card.isBlocked ? AppColors.success : AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(card.isBlocked ? 'Débloquer' : 'Bloquer',
                        style: GoogleFonts.poppins(fontSize: 13)),
                  ]),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Text('Supprimer', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.error)),
                  ]),
                ),
              ],
            ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ── 3D Card visual ────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                    child: _DetailCard(card: card, showNumber: _showNumber),
                  ),
                  const SizedBox(height: 8),
                  // Reveal number toggle
                  TextButton.icon(
                    onPressed: () => setState(() => _showNumber = !_showNumber),
                    icon: Icon(
                      _showNumber ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                      size: 16,
                    ),
                    label: Text(
                      _showNumber ? 'Masquer le numéro' : 'Afficher le numéro',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Info tiles ────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        _InfoSection(
                          title: 'Informations',
                          items: [
                            _InfoRow(
                              icon: Icons.credit_card_rounded,
                              label: 'Numéro',
                              value: _showNumber
                                  ? '4242 4242 4242 ${card.last4}'
                                  : card.maskedNumber,
                              onCopy: _showNumber
                                  ? () {
                                      Clipboard.setData(ClipboardData(
                                          text:
                                              '4242424242424242'));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Numéro copié !')),
                                      );
                                    }
                                  : null,
                            ),
                            _InfoRow(
                              icon: Icons.person_rounded,
                              label: 'Titulaire',
                              value: card.holderName,
                            ),
                            _InfoRow(
                              icon: Icons.calendar_today_rounded,
                              label: 'Expiration',
                              value: card.expiryFormatted,
                            ),
                            _InfoRow(
                              icon: Icons.badge_rounded,
                              label: 'Réseau',
                              value: card.networkLabel,
                            ),
                            _InfoRow(
                              icon: Icons.phone_android_rounded,
                              label: 'Type',
                              value: card.typeLabel,
                            ),
                            _InfoRow(
                              icon: Icons.circle_rounded,
                              label: 'Statut',
                              value: card.statusLabel,
                              valueColor: card.isActive
                                  ? AppColors.success
                                  : card.isBlocked
                                      ? AppColors.error
                                      : AppColors.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _InfoSection(
                          title: 'Dépenses ce mois',
                          items: [
                            _InfoRow(
                              icon: Icons.shopping_cart_rounded,
                              label: 'Dépensé',
                              value: AppFormatters.formatAmount(card.spentThisMonth),
                              valueColor: AppColors.error,
                            ),
                            _InfoRow(
                              icon: Icons.account_balance_wallet_rounded,
                              label: 'Disponible',
                              value: AppFormatters.formatAmount(card.availableLimit),
                              valueColor: AppColors.success,
                            ),
                            _InfoRow(
                              icon: Icons.tune_rounded,
                              label: 'Plafond mensuel',
                              value: AppFormatters.formatAmount(card.spendingLimit),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Spending progress
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Utilisation du plafond',
                                      style: GoogleFonts.poppins(
                                          fontSize: 13, fontWeight: FontWeight.w600)),
                                  Text(
                                    '${(card.spentThisMonth / card.spendingLimit * 100).toStringAsFixed(0)}%',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: (card.spentThisMonth / card.spendingLimit)
                                      .clamp(0.0, 1.0),
                                  backgroundColor: AppColors.border,
                                  color: AppColors.primary,
                                  minHeight: 10,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('0',
                                      style: GoogleFonts.poppins(
                                          fontSize: 10, color: AppColors.textSecondary)),
                                  Text(
                                    AppFormatters.formatAmountCompact(card.spendingLimit),
                                    style: GoogleFonts.poppins(
                                        fontSize: 10, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Action buttons
                        if (!card.isExpired) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: provider.isLoading
                                  ? null
                                  : () async {
                                      if (card.isBlocked) {
                                        await provider.unblockCard(card.id);
                                      } else {
                                        await _confirmToggleBlock(context, provider, card);
                                      }
                                    },
                              icon: Icon(
                                card.isBlocked
                                    ? Icons.lock_open_rounded
                                    : Icons.block_rounded,
                              ),
                              label: Text(
                                card.isBlocked ? 'Débloquer la carte' : 'Bloquer la carte',
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    card.isBlocked ? AppColors.success : AppColors.error,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _confirmDelete(context, provider, card),
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: AppColors.error),
                              label: Text('Supprimer la carte',
                                  style: GoogleFonts.poppins(
                                      color: AppColors.error, fontWeight: FontWeight.w600)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.error),
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _confirmToggleBlock(
      BuildContext context, CardProvider provider, BankCardModel card) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        actionsPadding: const EdgeInsets.all(12),
        title: Text(
          card.isBlocked ? 'Débloquer la carte ?' : 'Bloquer la carte ?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          card.isBlocked
              ? 'La carte sera réactivée et pourra être utilisée pour les paiements.'
              : 'Aucun paiement ne pourra être effectué avec cette carte jusqu\'à son déblocage.',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: card.isBlocked ? AppColors.success : AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(card.isBlocked ? 'Débloquer' : 'Bloquer',
                style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      if (card.isBlocked) {
        await provider.unblockCard(card.id);
      } else {
        await provider.blockCard(card.id);
      }
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, CardProvider provider, BankCardModel card) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        actionsPadding: const EdgeInsets.all(12),
        title: Text('Supprimer la carte ?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text(
          'Cette action est irréversible. La carte •••• ${card.last4} sera définitivement supprimée.',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text('Supprimer', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await provider.deleteCard(card.id);
      if (context.mounted) context.pop();
    }
  }
}

// ── Detail Card Visual ─────────────────────────────────────────

class _DetailCard extends StatelessWidget {
  final BankCardModel card;
  final bool showNumber;

  const _DetailCard({required this.card, required this.showNumber});

  @override
  Widget build(BuildContext context) {
    final gradient = card.network == CardNetwork.visa
        ? const LinearGradient(
            colors: [Color(0xFF1A237E), Color(0xFF283593)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF212121), Color(0xFF424242)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final displayNumber = showNumber ? '4242  4242  4242  ${card.last4}' : card.maskedNumber;

    return AspectRatio(
      aspectRatio: 1.6,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: (card.network == CardNetwork.visa
                      ? const Color(0xFF1A237E)
                      : const Color(0xFF212121))
                  .withValues(alpha: 0.45),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40, right: -40,
              child: Container(
                width: 160, height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -30, right: 60,
              child: Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
            ),
            if (card.isBlocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Icon(Icons.lock_rounded, color: Colors.white, size: 42),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40, height: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Center(
                          child: Icon(Icons.memory_rounded, size: 16, color: Colors.black54),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        card.typeLabel.toUpperCase(),
                        style: GoogleFonts.poppins(
                            fontSize: 10, color: Colors.white70, letterSpacing: 2),
                      ),
                    ],
                  ),
                  Text(
                    displayNumber,
                    style: GoogleFonts.spaceMono(
                        fontSize: 18, color: Colors.white, letterSpacing: 3),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TITULAIRE',
                              style: GoogleFonts.poppins(
                                  fontSize: 8, color: Colors.white54, letterSpacing: 1)),
                          Text(card.holderName,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('EXPIRE',
                              style: GoogleFonts.poppins(
                                  fontSize: 8, color: Colors.white54, letterSpacing: 1)),
                          Text(card.expiryFormatted,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      if (card.network == CardNetwork.visa)
                        Text('VISA',
                            style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1,
                                fontStyle: FontStyle.italic))
                      else
                        Row(
                          children: [
                            Container(
                              width: 24, height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFEB001B).withValues(alpha: 0.9),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(-10, 0),
                              child: Container(
                                width: 24, height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFF79E1B).withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Info Section ───────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final String title;
  final List<_InfoRow> items;

  const _InfoSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5)),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: items.asMap().entries.map((e) {
                final isLast = e.key == items.length - 1;
                return Column(
                  children: [
                    e.value,
                    if (!isLast)
                      const Divider(height: 1, indent: 52, color: AppColors.borderLight),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onCopy;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: Icon(icon, size: 18, color: AppColors.primary),
        title: Text(label,
            style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppColors.textPrimary)),
            if (onCopy != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onCopy,
                child: const Icon(Icons.copy_rounded, size: 14, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      );
}
