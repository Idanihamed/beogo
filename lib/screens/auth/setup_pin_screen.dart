import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/storage_service.dart';
import '../../providers/auth_provider.dart';

class SetupPinScreen extends StatefulWidget {
  final bool isFirstTime;
  const SetupPinScreen({super.key, this.isFirstTime = true});

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  final _pinCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _isConfirming = false;
  String _firstPin = '';

  final _defaultTheme = PinTheme(
    width: 64,
    height: 68,
    textStyle: GoogleFonts.poppins(
        fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primary),
    decoration: BoxDecoration(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
  );

  Future<void> _onCompleted(String pin) async {
    if (!_isConfirming) {
      setState(() {
        _firstPin = pin;
        _isConfirming = true;
      });
      _confirmCtrl.clear();
    } else {
      if (pin == _firstPin) {
        final storage = context.read<StorageService>();
        await storage.savePin(pin);

        if (widget.isFirstTime) {
          final auth = mounted ? context.read<AuthProvider>() : null;
          if (auth != null) await auth.completeRegistration(storage);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN configuré avec succès ! ✅'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/home');
      } else {
        setState(() {
          _isConfirming = false;
          _firstPin = '';
        });
        _pinCtrl.clear();
        _confirmCtrl.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Les PINs ne correspondent pas. Réessayez.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final focusedTheme = _defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              // Icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                    child: Text('🔐', style: TextStyle(fontSize: 44))),
              ),
              const SizedBox(height: 24),

              Text(
                _isConfirming ? 'Confirmez votre PIN' : 'Créez votre PIN',
                style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                _isConfirming
                    ? 'Répétez votre PIN à 4 chiffres'
                    : 'Votre PIN sécurise vos transactions',
                style: GoogleFonts.poppins(
                    fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Step indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StepDot(
                      label: '1', isActive: !_isConfirming, isDone: _isConfirming),
                  Container(
                    width: 40,
                    height: 2,
                    color: _isConfirming ? AppColors.primary : AppColors.border,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  _StepDot(label: '2', isActive: _isConfirming, isDone: false),
                ],
              ),
              const SizedBox(height: 40),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Pinput(
                  key: ValueKey(_isConfirming),
                  controller: _isConfirming ? _confirmCtrl : _pinCtrl,
                  length: 4,
                  obscureText: true,
                  obscuringCharacter: '●',
                  defaultPinTheme: _defaultTheme,
                  focusedPinTheme: focusedTheme,
                  onCompleted: _onCompleted,
                ),
              ),

              const Spacer(),

              if (!_isConfirming)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: AppColors.info, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Ce PIN sera requis pour chaque transaction. Ne le partagez jamais.',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              if (_isConfirming)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isConfirming = false;
                      _firstPin = '';
                    });
                    _pinCtrl.clear();
                    _confirmCtrl.clear();
                  },
                  child: Text(
                    '← Modifier le PIN',
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isDone;

  const _StepDot(
      {required this.label, required this.isActive, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isActive || isDone ? AppColors.primary : AppColors.border,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: isDone
            ? const Icon(Icons.check, color: Colors.white, size: 16)
            : Text(
                label,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color:
                        isActive ? Colors.white : AppColors.textSecondary),
              ),
      ),
    );
  }
}
