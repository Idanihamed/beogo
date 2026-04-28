import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../providers/account_provider.dart';
import '../../providers/bank_account_provider.dart';
import '../../models/bank_account_model.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _amountCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  
  int _paymentMethodIndex = 0; // 0=Mobile Money, 1=Bank Transfer
  String _selectedProvider = 'orange_money';
  BankAccountModel? _selectedBankAccount;
  int _step = 1;

  double get _amount =>
      double.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
      
  double get _fee => _paymentMethodIndex == 0 ? AppConstants.withdrawalFee : AppConstants.bankTransferFee;
  double get _total => _amount + _fee;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accounts = context.read<BankAccountProvider>().verifiedAccounts;
      if (accounts.isNotEmpty) {
        setState(() => _selectedBankAccount = accounts.first);
      }
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _withdraw() async {
    final account = context.read<AccountProvider>();
    final isBank = _paymentMethodIndex == 1;

    final ok = await account.withdraw(
      amount: _amount,
      paymentMethod: isBank ? 'bankTransfer' : _selectedProvider,
      phoneNumber: isBank ? (_selectedBankAccount?.accountNumber ?? '') : _phoneCtrl.text,
      pin: _pinCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _step = 4);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(account.error ?? 'Solde insuffisant'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: _step == 1 ? () => context.pop() : () => setState(() => _step--),
        ),
        title: Text(['', 'Retrait', 'Destination', 'PIN', 'Succès'][_step]),
      ),
      body: _step == 4 ? _buildSuccess() : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_step == 1) ...[
              // Tab Selector
              _buildTabSelector(),
              const SizedBox(height: 24),

              // Balance info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Disponible',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8))),
                        Text(
                          AppFormatters.formatAmount(
                              account.account?.availableBalance ?? 0),
                          style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              AmountTextField(
                controller: _amountCtrl,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Frais : ${AppFormatters.formatAmount(_fee)} • Minimum : ${AppFormatters.formatAmount(_paymentMethodIndex == 0 ? AppConstants.minWithdrawal : AppConstants.minBankTransfer)}',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (_amount >= (_paymentMethodIndex == 0 ? AppConstants.minWithdrawal : AppConstants.minBankTransfer)) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _Row('Montant', AppFormatters.formatAmount(_amount)),
                      _Row('Frais', AppFormatters.formatAmount(_fee)),
                      const Divider(),
                      _Row('Total débité', AppFormatters.formatAmount(_total),
                          isBold: true, color: AppColors.error),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              BeogoButton(
                label: 'Continuer',
                onPressed: _canProceedToStep2(account) ? () => setState(() => _step = 2) : null,
              ),
            ] else if (_step == 2) ...[
              if (_paymentMethodIndex == 0) ...[
                Text('Choisir l\'opérateur',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                ...AppConstants.mobileMoneyProviders.map((p) {
                  final isSelected = _selectedProvider == p['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedProvider = p['id']!),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primarySurface : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(p['logo']!, style: const TextStyle(fontSize: 26)),
                          const SizedBox(width: 12),
                          Text(p['name']!,
                              style: GoogleFonts.poppins(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          const Spacer(),
                          if (isSelected)
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.primary),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                BeogoTextField(
                  label: 'Numéro de réception',
                  hint: '07 00 00 00',
                  controller: _phoneCtrl,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ] else ...[
                Text('Vers quel compte ?',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                _buildBankSelector(),
              ],
              const SizedBox(height: 24),
              BeogoButton(
                label: 'Confirmer et saisir PIN',
                onPressed: _canProceedToStep3() ? () => setState(() => _step = 3) : null,
              ),
            ] else if (_step == 3) ...[
              Center(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      width: 70, height: 70,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                          child: Text('🔐', style: TextStyle(fontSize: 34))),
                    ),
                    const SizedBox(height: 16),
                    Text('Entrez votre PIN',
                        style: GoogleFonts.poppins(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      'Confirmez le retrait de ${AppFormatters.formatAmount(_total)}',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 32),
                    BeogoTextField(
                        label: 'PIN (4 chiffres)',
                        hint: '••••',
                        controller: _pinCtrl,
                        obscureText: true,
                        maxLength: 4,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {})),
                    const SizedBox(height: 24),
                    BeogoButton(
                      label: 'Valider le retrait',
                      onPressed: _pinCtrl.text.length == 4 ? _withdraw : null,
                      isLoading: account.isLoading,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _canProceedToStep2(AccountProvider account) {
    if (_total > (account.account?.availableBalance ?? 0)) return false;
    if (_paymentMethodIndex == 0) {
      return _amount >= AppConstants.minWithdrawal;
    } else {
      return _amount >= AppConstants.minBankTransfer;
    }
  }

  bool _canProceedToStep3() {
    if (_paymentMethodIndex == 0) {
      return _phoneCtrl.text.length >= 8;
    } else {
      return _selectedBankAccount != null;
    }
  }

  Widget _buildTabSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _paymentMethodIndex = 0),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _paymentMethodIndex == 0 ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: _paymentMethodIndex == 0
                      ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)]
                      : [],
                ),
                child: Center(
                  child: Text('📱 Mobile Money',
                      style: GoogleFonts.poppins(
                          fontWeight: _paymentMethodIndex == 0 ? FontWeight.bold : FontWeight.w500,
                          color: _paymentMethodIndex == 0 ? AppColors.textPrimary : AppColors.textSecondary)),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _paymentMethodIndex = 1),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _paymentMethodIndex == 1 ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: _paymentMethodIndex == 1
                      ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)]
                      : [],
                ),
                child: Center(
                  child: Text('🏦 Banque',
                      style: GoogleFonts.poppins(
                          fontWeight: _paymentMethodIndex == 1 ? FontWeight.bold : FontWeight.w500,
                          color: _paymentMethodIndex == 1 ? AppColors.textPrimary : AppColors.textSecondary)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBankSelector() {
    final accounts = context.watch<BankAccountProvider>().verifiedAccounts;
    if (accounts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Icon(Icons.account_balance_rounded, color: AppColors.warning, size: 32),
            const SizedBox(height: 12),
            Text('Aucun compte bancaire vérifié',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            BeogoButton.outlined(
              label: 'Ajouter un compte',
              onPressed: () => context.push('/bank-accounts/add'),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => _showAccountSelector(accounts),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary),
        ),
        child: Row(
          children: [
            Text(_selectedBankAccount?.bankLogo ?? '🏦', style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selectedBankAccount?.bankName ?? '',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  Text(_selectedBankAccount?.maskedAccountNumber ?? '',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  void _showAccountSelector(List<BankAccountModel> accounts) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text('Sélectionner un compte',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            ...accounts.map((account) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  leading: Text(account.bankLogo, style: const TextStyle(fontSize: 24)),
                  title: Text(account.bankName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  subtitle: Text(account.maskedAccountNumber, style: GoogleFonts.poppins(fontSize: 12)),
                  trailing: _selectedBankAccount?.id == account.id
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedBankAccount = account);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('✅', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 24),
          Text(_paymentMethodIndex == 0 ? 'Retrait effectué !' : 'Virement initié !',
              style: GoogleFonts.poppins(
                  fontSize: 26, fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(
            '${AppFormatters.formatAmount(_amount)} '
            '${_paymentMethodIndex == 0 ? 'envoyés vers votre compte Mobile Money' : 'en cours de transfert vers ${_selectedBankAccount?.bankName}'}',
            style: GoogleFonts.poppins(
                fontSize: 14, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(_paymentMethodIndex == 0 ? 'Traitement en moins de 5 minutes' : 'Traitement sous ${AppConstants.bankTransferDelay}',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 48),
          BeogoButton(
            label: 'Retour à l\'accueil',
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;
  const _Row(this.label, this.value, {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textSecondary)),
          const Spacer(),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                  color: color ?? AppColors.textPrimary)),
        ],
      ),
    );
  }
}
