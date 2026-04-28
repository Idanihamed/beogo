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

class DepositScreen extends StatefulWidget {
  const DepositScreen({super.key});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final _amountCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  
  int _paymentMethodIndex = 0; // 0 = Mobile Money, 1 = Banque
  String _selectedProvider = 'orange_money';
  BankAccountModel? _selectedBankAccount;
  int _step = 1; // 1=amount, 2=confirm, 3=success

  final _quickAmounts = [1000.0, 5000.0, 10000.0, 25000.0, 50000.0, 100000.0];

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
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;

  Future<void> _deposit() async {
    final account = context.read<AccountProvider>();
    final isBank = _paymentMethodIndex == 1;

    final ok = await account.deposit(
      amount: _amount,
      paymentMethod: isBank ? 'bankTransfer' : _selectedProvider,
      phoneNumber: isBank ? (_selectedBankAccount?.accountNumber ?? '') : _phoneCtrl.text,
    );
    if (ok && mounted) setState(() => _step = 3);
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
        title: Text(['', 'Dépôt', 'Confirmation', 'Succès'][_step]),
      ),
      body: _step == 3 ? _buildSuccess() : _buildForm(account),
    );
  }

  Widget _buildForm(AccountProvider account) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_step == 1) ...[
            // Tab Selector
            _buildTabSelector(),
            const SizedBox(height: 24),

            if (_paymentMethodIndex == 0) ...[
              // -- Mobile Money Selection --
              Text('Choisir l\'opérateur',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              ...AppConstants.mobileMoneyProviders.map((p) {
                final isSelected = _selectedProvider == p['id'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedProvider = p['id']!),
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
                        Text(p['logo']!, style: const TextStyle(fontSize: 26)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['name']!,
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary)),
                              Text('Frais : 0 FCFA',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, color: AppColors.success)),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.primary, size: 22),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),

              // Phone
              BeogoTextField(
                label: 'Numéro mobile money',
                hint: '07 00 00 00',
                controller: _phoneCtrl,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
            ] else ...[
              // -- Bank Account Selection --
              Text('Depuis le compte',
                  style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              _buildBankSelector(),
            ],

            const SizedBox(height: 24),

            // Amount
            AmountTextField(controller: _amountCtrl, onChanged: (_) => setState(() {})),
            const SizedBox(height: 16),

            // Quick amounts
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickAmounts.map((a) {
                return GestureDetector(
                  onTap: () => setState(
                      () => _amountCtrl.text = a.toStringAsFixed(0)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _amount == a
                          ? AppColors.primarySurface
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _amount == a
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      AppFormatters.formatAmountCompact(a),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _amount == a
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            BeogoButton(
              label: 'Continuer',
              onPressed: _canProceedToStep2() ? () => setState(() => _step = 2) : null,
              icon: Icons.arrow_forward_rounded,
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Minimum ${AppFormatters.formatAmount(_paymentMethodIndex == 0 ? AppConstants.minDeposit : AppConstants.minBankTransfer)}',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
          ] else ...[
            // Step 2: Confirm
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10)
                ],
              ),
              child: Column(
                children: [
                  Text(_paymentMethodIndex == 0 ? '📱' : '🏦', style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                    AppFormatters.formatAmount(_amount),
                    style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _paymentMethodIndex == 0 
                      ? AppConstants.mobileMoneyProviders.firstWhere((p) => p['id'] == _selectedProvider)['name']!
                      : _selectedBankAccount?.bankName ?? 'Banque',
                    style: GoogleFonts.poppins(
                        fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const Divider(height: 30),
                  _ConfirmRow('Montant', AppFormatters.formatAmount(_amount)),
                  _ConfirmRow('Frais', '0 FCFA'),
                  _ConfirmRow('Net crédité', AppFormatters.formatAmount(_amount),
                      valueColor: AppColors.success),
                  if (_paymentMethodIndex == 0 && _phoneCtrl.text.isNotEmpty)
                    _ConfirmRow('Numéro', '+226 ${_phoneCtrl.text}'),
                  if (_paymentMethodIndex == 1 && _selectedBankAccount != null)
                    _ConfirmRow('Compte', _selectedBankAccount!.maskedAccountNumber),
                ],
              ),
            ),
            const SizedBox(height: 24),
            BeogoButton(
              label: 'Confirmer le dépôt',
              onPressed: _deposit,
              isLoading: account.isLoading,
              icon: Icons.check_rounded,
            ),
          ],
        ],
      ),
    );
  }

  bool _canProceedToStep2() {
    if (_paymentMethodIndex == 0) {
      return _amount >= AppConstants.minDeposit;
    } else {
      return _amount >= AppConstants.minBankTransfer && _selectedBankAccount != null;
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
            const SizedBox(height: 4),
            Text('Ajoutez un compte pour effectuer un dépôt.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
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
          Text('Dépôt réussi !',
              style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(
            '${AppFormatters.formatAmount(_amount)} ont été crédités sur votre compte BEOGO',
            style: GoogleFonts.poppins(
                fontSize: 14, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          BeogoButton(
            label: 'Retour à l\'accueil',
            onPressed: () => context.go('/home'),
          ),
          const SizedBox(height: 12),
          BeogoButton.outlined(
            label: 'Voir les transactions',
            onPressed: () => context.go('/transactions'),
          ),
        ],
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ConfirmRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textSecondary)),
          const Spacer(),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.textPrimary)),
        ],
      ),
    );
  }
}
