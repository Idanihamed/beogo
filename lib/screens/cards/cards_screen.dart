import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card_model.dart';
import '../../providers/card_provider.dart';

class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CardProvider>().loadCards();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CardProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Mes Cartes', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: () => context.push('/cards/add'),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text('Ajouter', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : provider.cards.isEmpty
              ? _buildEmpty()
              : _buildContent(provider),
    );
  }

  Widget _buildContent(CardProvider provider) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card Carousel ──────────────────────────────────
          SizedBox(
            height: 220,
            child: PageView.builder(
              itemCount: provider.cards.length + 1,
              padEnds: false,
              controller: PageController(viewportFraction: 0.88),
              itemBuilder: (context, index) {
                if (index == provider.cards.length) {
                  return _AddCardSlide(onTap: () => context.push('/cards/add'));
                }
                return _CardWidget(
                  card: provider.cards[index],
                  onTap: () => context.push('/cards/${provider.cards[index].id}'),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // ── Summary row ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _SummaryTile(
                  icon: Icons.credit_card_rounded,
                  label: 'Cartes actives',
                  value: '${provider.activeCount}',
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                _SummaryTile(
                  icon: Icons.lock_rounded,
                  label: 'Bloquées',
                  value: '${provider.cards.where((c) => c.isBlocked).length}',
                  color: AppColors.error,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Cards List ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Toutes mes cartes',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: provider.cards.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, i) => _CardListTile(
              card: provider.cards[i],
              onTap: () => ctx.push('/cards/${provider.cards[i].id}'),
              onBlock: () async {
                if (provider.cards[i].isBlocked) {
                  await provider.unblockCard(provider.cards[i].id);
                } else {
                  await provider.blockCard(provider.cards[i].id);
                }
              },
              onSetDefault: () => provider.setDefaultCard(provider.cards[i].id),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('💳', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Aucune carte', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Ajoutez votre première carte bancaire',
              style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/cards/add'),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Ajouter une carte'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card Widget (carousel) ─────────────────────────────────────

class _CardWidget extends StatelessWidget {
  final BankCardModel card;
  final VoidCallback onTap;

  const _CardWidget({required this.card, required this.onTap});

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8, left: 20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (card.network == CardNetwork.visa
                      ? const Color(0xFF1A237E)
                      : const Color(0xFF212121))
                  .withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -30, right: -30,
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -20, right: 40,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            if (card.isBlocked)
              Positioned(
                top: 12, right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Bloquée',
                      style: GoogleFonts.poppins(
                          fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            if (card.isDefault && !card.isBlocked)
              Positioned(
                top: 12, right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Par défaut',
                      style: GoogleFonts.poppins(
                          fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top row: chip + type
                  Row(
                    children: [
                      Container(
                        width: 36, height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Center(
                          child: Icon(Icons.memory_rounded, size: 16, color: Colors.black54),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(card.typeLabel,
                            style: GoogleFonts.poppins(
                                fontSize: 9, color: Colors.white70, letterSpacing: 1)),
                      ),
                    ],
                  ),
                  // Card number
                  Text(
                    card.maskedNumber,
                    style: GoogleFonts.spaceMono(
                        fontSize: 16, color: Colors.white, letterSpacing: 2),
                  ),
                  // Bottom row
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
                                  fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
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
                                  fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      // Network logo
                      _NetworkLogo(network: card.network),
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

class _AddCardSlide extends StatelessWidget {
  final VoidCallback onTap;
  const _AddCardSlide({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8, left: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 2, strokeAlign: BorderSide.strokeAlignInside),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: 12),
            Text('Ajouter une carte',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text('Visa, Mastercard',
                style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ── Network Logo ───────────────────────────────────────────────

class _NetworkLogo extends StatelessWidget {
  final CardNetwork network;
  const _NetworkLogo({required this.network});

  @override
  Widget build(BuildContext context) {
    if (network == CardNetwork.visa) {
      return Text('VISA',
          style: GoogleFonts.poppins(
              fontSize: 18, fontWeight: FontWeight.w900,
              color: Colors.white, letterSpacing: 1, fontStyle: FontStyle.italic));
    }
    return Row(
      children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFEB001B).withValues(alpha: 0.9),
          ),
        ),
        Transform.translate(
          offset: const Offset(-8, 0),
          child: Container(
            width: 22, height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF79E1B).withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Card List Tile ─────────────────────────────────────────────

class _CardListTile extends StatelessWidget {
  final BankCardModel card;
  final VoidCallback onTap;
  final VoidCallback onBlock;
  final VoidCallback onSetDefault;

  const _CardListTile({
    required this.card,
    required this.onTap,
    required this.onBlock,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = card.isActive
        ? AppColors.success
        : card.isBlocked
            ? AppColors.error
            : AppColors.warning;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: (card.network == CardNetwork.visa
                        ? const Color(0xFF1A237E)
                        : const Color(0xFF212121))
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.credit_card_rounded,
                color: card.network == CardNetwork.visa
                    ? const Color(0xFF1A237E)
                    : const Color(0xFF212121),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(card.networkLabel,
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Text('•••• ${card.last4}',
                          style: GoogleFonts.spaceMono(
                              fontSize: 13, color: AppColors.textSecondary)),
                      if (card.isDefault) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('Défaut',
                              style: GoogleFonts.poppins(
                                  fontSize: 9, color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(card.statusLabel,
                          style: GoogleFonts.poppins(fontSize: 11, color: statusColor)),
                      const SizedBox(width: 10),
                      Text(card.typeLabel,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary)),
                      const Spacer(),
                      Text('Exp. ${card.expiryFormatted}',
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Spending bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: card.spendingLimit > 0
                          ? (card.spentThisMonth / card.spendingLimit).clamp(0.0, 1.0)
                          : 0,
                      backgroundColor: AppColors.border,
                      color: AppColors.primary,
                      minHeight: 4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${AppFormatters.formatAmountCompact(card.spentThisMonth)} / ${AppFormatters.formatAmountCompact(card.spendingLimit)} ce mois',
                    style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            // Actions menu
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary, size: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (val) {
                if (val == 'block') onBlock();
                if (val == 'default') onSetDefault();
                if (val == 'detail') onTap();
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'detail',
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.info),
                    const SizedBox(width: 8),
                    Text('Voir détails', style: GoogleFonts.poppins(fontSize: 13)),
                  ]),
                ),
                if (!card.isDefault && card.isActive)
                  PopupMenuItem(
                    value: 'default',
                    child: Row(children: [
                      const Icon(Icons.star_rounded, size: 18, color: AppColors.secondary),
                      const SizedBox(width: 8),
                      Text('Définir par défaut', style: GoogleFonts.poppins(fontSize: 13)),
                    ]),
                  ),
                PopupMenuItem(
                  value: 'block',
                  child: Row(children: [
                    Icon(
                      card.isBlocked ? Icons.lock_open_rounded : Icons.block_rounded,
                      size: 18,
                      color: card.isBlocked ? AppColors.success : AppColors.error,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      card.isBlocked ? 'Débloquer' : 'Bloquer',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                  ]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Summary Tile ───────────────────────────────────────────────

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: GoogleFonts.poppins(
                          fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                  Text(label,
                      style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      );
}
