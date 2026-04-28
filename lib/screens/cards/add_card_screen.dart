import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../models/bank_card_model.dart';
import '../../providers/card_provider.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _numberCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  CardType _selectedType = CardType.virtual;
  CardNetwork _selectedNetwork = CardNetwork.visa;
  bool _isCvvFocused = false;
  bool _showSuccess = false;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _flipAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _flipController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _flipController.dispose();
    _numberCtrl.dispose();
    _nameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  void _onCvvFocus(bool focused) {
    setState(() => _isCvvFocused = focused);
    if (focused) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
  }

  String get _formattedNumber {
    final raw = _numberCtrl.text.replaceAll(' ', '');
    if (raw.isEmpty) return '**** **** **** ****';
    final padded = raw.padRight(16, '•');
    final parts = [
      padded.substring(0, 4),
      padded.substring(4, 8),
      padded.substring(8, 12),
      padded.substring(12, 16),
    ];
    return parts.join('  ');
  }

  String get _formattedExpiry {
    final raw = _expiryCtrl.text.replaceAll('/', '');
    if (raw.isEmpty) return 'MM/AA';
    if (raw.length <= 2) return raw;
    return '${raw.substring(0, 2)}/${raw.substring(2)}';
  }

  // Auto-detect network from first digit
  CardNetwork _detectNetwork(String number) {
    if (number.startsWith('4')) return CardNetwork.visa;
    if (number.startsWith('5') || number.startsWith('2')) return CardNetwork.mastercard;
    return _selectedNetwork;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final parts = _expiryCtrl.text.split('/');
    final month = int.tryParse(parts[0]) ?? 1;
    final year = int.tryParse('20${parts[1]}') ?? 2026;

    final provider = context.read<CardProvider>();
    final ok = await provider.addCard(
      holderName: _nameCtrl.text.trim(),
      cardNumber: _numberCtrl.text,
      expiryMonth: month,
      expiryYear: year,
      cardType: _selectedType,
      network: _selectedNetwork,
    );

    if (ok && mounted) {
      setState(() => _showSuccess = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CardProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Ajouter une carte',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: _showSuccess ? _buildSuccess() : _buildForm(provider),
    );
  }

  // ── Success ────────────────────────────────────────────────

  Widget _buildSuccess() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 100, height: 100,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.primary, size: 52),
            ),
          ),
          const SizedBox(height: 24),
          Text('Carte ajoutée !',
              style: GoogleFonts.poppins(
                  fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Votre nouvelle carte a été ajoutée avec succès.',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
              textAlign: TextAlign.center),
          const SizedBox(height: 48),
          BeogoButton(
            label: 'Voir mes cartes',
            onPressed: () => context.go('/cards'),
            icon: Icons.credit_card_rounded,
          ),
          const SizedBox(height: 12),
          BeogoButton.outlined(
            label: 'Retour à l\'accueil',
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }

  // ── Form ───────────────────────────────────────────────────

  Widget _buildForm(CardProvider provider) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Live Card Preview ──────────────────────────
            _LiveCardPreview(
              number: _formattedNumber,
              name: _nameCtrl.text.isEmpty
                  ? 'NOM DU TITULAIRE'
                  : _nameCtrl.text.toUpperCase(),
              expiry: _formattedExpiry,
              cvv: _cvvCtrl.text.isEmpty ? '•••' : _cvvCtrl.text,
              network: _selectedNetwork,
              isCvvFocused: _isCvvFocused,
              flipAnimation: _flipAnimation,
            ),
            const SizedBox(height: 28),

            // ── Card Type ─────────────────────────────────
            Text('Type de carte',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Row(
              children: [
                _TypeChip(
                  label: '🖥️  Virtuelle',
                  selected: _selectedType == CardType.virtual,
                  onTap: () => setState(() => _selectedType = CardType.virtual),
                ),
                const SizedBox(width: 10),
                _TypeChip(
                  label: '💳  Physique',
                  selected: _selectedType == CardType.physical,
                  onTap: () => setState(() => _selectedType = CardType.physical),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Network ───────────────────────────────────
            Text('Réseau',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Row(
              children: [
                _NetworkChip(
                  label: 'Visa',
                  selected: _selectedNetwork == CardNetwork.visa,
                  onTap: () => setState(() => _selectedNetwork = CardNetwork.visa),
                  color: const Color(0xFF1A237E),
                ),
                const SizedBox(width: 10),
                _NetworkChip(
                  label: 'Mastercard',
                  selected: _selectedNetwork == CardNetwork.mastercard,
                  onTap: () => setState(() => _selectedNetwork = CardNetwork.mastercard),
                  color: const Color(0xFF212121),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ── Card Number ───────────────────────────────
            TextFormField(
              controller: _numberCtrl,
              keyboardType: TextInputType.number,
              maxLength: 19,
              decoration: InputDecoration(
                labelText: 'Numéro de carte',
                hintText: '0000 0000 0000 0000',
                prefixIcon: const Icon(Icons.credit_card_rounded, color: AppColors.primary),
                counterText: '',
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _CardNumberFormatter(),
              ],
              onChanged: (v) {
                setState(() {
                  _selectedNetwork = _detectNetwork(v.replaceAll(' ', ''));
                });
              },
              validator: (v) {
                if (v == null || v.replaceAll(' ', '').length < 16) {
                  return 'Numéro de carte invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Holder Name ───────────────────────────────
            BeogoTextField(
              label: 'Nom du titulaire',
              hint: 'Ex: AMINATA OUEDRAOGO',
              controller: _nameCtrl,
              prefixIcon: Icons.person_rounded,
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nom requis';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Expiry + CVV ──────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expiryCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 5,
                    decoration: InputDecoration(
                      labelText: 'Date d\'expiration',
                      hintText: 'MM/AA',
                      prefixIcon:
                          const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: AppColors.primary, width: 2),
                      ),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      _ExpiryFormatter(),
                    ],
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (v == null || v.length < 5) return 'Invalide';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Focus(
                    onFocusChange: _onCvvFocus,
                    child: TextFormField(
                      controller: _cvvCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      obscureText: !_isCvvFocused,
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        hintText: '•••',
                        prefixIcon:
                            const Icon(Icons.lock_rounded, color: AppColors.primary),
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                              const BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (v == null || v.length < 3) return 'Invalide';
                        return null;
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Security note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security_rounded, color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Vos informations sont chiffrées et sécurisées selon la norme PCI-DSS.',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            BeogoButton(
              label: 'Ajouter la carte',
              onPressed: _submit,
              isLoading: provider.isLoading,
              icon: Icons.add_rounded,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Live Card Preview ──────────────────────────────────────────

class _LiveCardPreview extends StatelessWidget {
  final String number;
  final String name;
  final String expiry;
  final String cvv;
  final CardNetwork network;
  final bool isCvvFocused;
  final Animation<double> flipAnimation;

  const _LiveCardPreview({
    required this.number,
    required this.name,
    required this.expiry,
    required this.cvv,
    required this.network,
    required this.isCvvFocused,
    required this.flipAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: flipAnimation,
      builder: (_, __) {
        final isBack = flipAnimation.value > 0.5;
        final angle = flipAnimation.value * 3.14159;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: isBack ? _buildBack() : _buildFront(),
        );
      },
    );
  }

  Widget _buildFront() {
    final gradient = network == CardNetwork.visa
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

    return AspectRatio(
      aspectRatio: 1.6,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (network == CardNetwork.visa
                      ? const Color(0xFF1A237E)
                      : const Color(0xFF212121))
                  .withValues(alpha: 0.4),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -30, right: -30,
              child: Container(
                width: 130, height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36, height: 26,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Center(
                          child: Icon(Icons.memory_rounded, size: 14, color: Colors.black54),
                        ),
                      ),
                      const Spacer(),
                      if (network == CardNetwork.visa)
                        Text('VISA',
                            style: GoogleFonts.poppins(
                                fontSize: 20, fontWeight: FontWeight.w900,
                                color: Colors.white, fontStyle: FontStyle.italic))
                      else
                        Row(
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
                        ),
                    ],
                  ),
                  Text(number,
                      style: GoogleFonts.spaceMono(
                          fontSize: 15, color: Colors.white, letterSpacing: 2)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TITULAIRE',
                              style: GoogleFonts.poppins(
                                  fontSize: 8, color: Colors.white54, letterSpacing: 1)),
                          Text(name,
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('EXPIRE',
                              style: GoogleFonts.poppins(
                                  fontSize: 8, color: Colors.white54, letterSpacing: 1)),
                          Text(expiry,
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: Colors.white,
                                  fontWeight: FontWeight.bold)),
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

  Widget _buildBack() {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: AspectRatio(
        aspectRatio: 1.6,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B2F),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Magnetic stripe
              Container(
                height: 44,
                margin: const EdgeInsets.only(top: 24),
                color: const Color(0xFF0D0D0D),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 36,
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 56, height: 36,
                      color: Colors.white,
                      alignment: Alignment.center,
                      child: Text(
                        cvv,
                        style: GoogleFonts.spaceMono(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text('CVV',
                    style: GoogleFonts.poppins(
                        fontSize: 10, color: Colors.white54, letterSpacing: 2)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Type / Network Chips ───────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primarySurface : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
}

class _NetworkChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  const _NetworkChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.08) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : AppColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? color : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
}

// ── Input Formatters ───────────────────────────────────────────

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '');
    if (digits.length <= 2) return newValue.copyWith(text: digits);
    final formatted = '${digits.substring(0, 2)}/${digits.substring(2)}';
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
