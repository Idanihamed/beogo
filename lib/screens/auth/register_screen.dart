import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _acceptTerms = false;

  @override
  void dispose() {
    for (final c in [_firstNameCtrl, _lastNameCtrl, _emailCtrl,
        _phoneCtrl, _passwordCtrl, _confirmCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Veuillez accepter les conditions d\'utilisation'),
      ));
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: '+226${_phoneCtrl.text.trim()}',
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    if (success) {
      context.push('/auth/verify-otp', extra: _phoneCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Créer un compte',
            style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rejoignez BEOGO 🇧🇫',
                style: GoogleFonts.poppins(
                    fontSize: 24, fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary),
              ),
              Text(
                'Créez votre compte pour commencer à épargner',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 28),

              // Name row
              Row(
                children: [
                  Expanded(
                    child: BeogoTextField(
                      label: 'Prénom',
                      hint: 'Aminata',
                      controller: _firstNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      validator: AppValidators.validateName,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BeogoTextField(
                      label: 'Nom',
                      hint: 'Ouédraogo',
                      controller: _lastNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      validator: AppValidators.validateName,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              BeogoTextField(
                label: 'Email',
                hint: 'votrenom@gmail.com',
                controller: _emailCtrl,
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.validateEmail,
              ),
              const SizedBox(height: 16),

              PhoneTextField(
                controller: _phoneCtrl,
                validator: AppValidators.validatePhone,
              ),
              const SizedBox(height: 16),

              BeogoTextField(
                label: 'Mot de passe',
                hint: 'Minimum 8 caractères',
                controller: _passwordCtrl,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
                validator: AppValidators.validatePassword,
              ),
              const SizedBox(height: 16),

              BeogoTextField(
                label: 'Confirmer le mot de passe',
                hint: 'Répétez votre mot de passe',
                controller: _confirmCtrl,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
                validator: (v) {
                  if (v != _passwordCtrl.text) return 'Les mots de passe ne correspondent pas';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Terms
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _acceptTerms = !_acceptTerms),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: AppColors.textSecondary),
                            children: [
                              const TextSpan(text: 'J\'accepte les '),
                              TextSpan(
                                text: 'Conditions d\'utilisation',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600),
                              ),
                              const TextSpan(text: ' et la '),
                              TextSpan(
                                text: 'Politique de confidentialité',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              BeogoButton(
                label: 'Créer mon compte',
                onPressed: _register,
                isLoading: auth.isLoading,
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Déjà un compte ? ',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textSecondary)),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text('Se connecter',
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
