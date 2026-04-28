import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_button.dart';
import '../../core/widgets/beogo_text_field.dart';
import '../../models/bank_account_model.dart';
import '../../providers/account_provider.dart';
import '../../providers/bank_account_provider.dart';

class BankTransferScreen extends StatefulWidget {
  const BankTransferScreen({super.key});

  @override
  State<BankTransferScreen> createState() => _BankTransferScreenState();
}

class _BankTransferScreenState extends State<BankTransferScreen> {
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  BankAccountModel? _selectedAccount;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accounts = context.read<BankAccountProvider>().verifiedAccounts;
      if (accounts.isNotEmpty) {
        setState(() {
          _selectedAccount = context.read<BankAccountProvider>().defaultAccount ?? accounts.first;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _processTransfer() async {
    if (!_formKey.currentState!.validate() || _selectedAccount == null) return;

    final amountStr = _amountController.text.replaceAll(' ', '');
    final amount = double.tryParse(amountStr) ?? 0;
    
    final accountProvider = context.read<AccountProvider>();
    final balance = accountProvider.account?.availableBalance ?? 0;

    if (amount > balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Solde insuffisant'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isProcessing = true);

    // Simulate transfer processing
    await Future.delayed(const Duration(seconds: 2));

    // Actually update balance (withdrawing from Beogo to Bank)
    await accountProvider.withdraw(
      amount: amount,
      paymentMethod: 'bankTransfer',
      phoneNumber: _selectedAccount!.accountNumber,
      pin: '0000', // Mock pin pour simuler la validation
    );

    if (mounted) {
      setState(() => _isProcessing = false);
      _showSuccessSheet(amount);
    }
  }

  void _showSuccessSheet(double amount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 40),
            ),
            const SizedBox(height: 24),
            Text('Virement initié',
                style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text(
              '${AppFormatters.formatAmount(amount)} vers ${_selectedAccount!.bankName}',
              style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Le virement arrivera sur votre compte bancaire d\'ici ${AppConstants.bankTransferDelay}.',
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            BeogoButton(
              label: 'Retour à l\'accueil',
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/home');
              },
            ),
            SizedBox(height: MediaQuery.of(ctx).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  void _showAccountSelector() {
    final accounts = context.read<BankAccountProvider>().verifiedAccounts;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text('Sélectionner le compte',
                  style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            ...accounts.map((account) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(account.bankLogo,
                          style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                  title: Text(account.bankName,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  subtitle: Text(account.maskedAccountNumber,
                      style: GoogleFonts.poppins(fontSize: 12)),
                  trailing: _selectedAccount?.id == account.id
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    setState(() => _selectedAccount = account);
                    Navigator.pop(ctx);
                  },
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = context.watch<AccountProvider>().account?.availableBalance ?? 0;
    final verifiedAccounts = context.watch<BankAccountProvider>().verifiedAccounts;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text('Virement bancaire',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      ),
      body: verifiedAccounts.isEmpty
          ? _buildNoAccounts(context)
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Source Info (Beogo Account)
                          _buildSourceCard(balance),
                          const SizedBox(height: 24),
                          
                          // Arrow icon between accounts
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(Icons.arrow_downward_rounded,
                                  color: AppColors.primary, size: 20),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Target Info (Bank Account)
                          _buildTargetCard(),
                          const SizedBox(height: 32),

                          // Amount input
                          Text(
                            'Montant à transférer',
                            style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 12),
                          AmountTextField(
                            controller: _amountController,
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
                                  'Minimum : ${AppFormatters.formatAmount(AppConstants.minBankTransfer)}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          BeogoTextField(
                            label: 'Motif (Optionnel)',
                            controller: _reasonController,
                            hint: 'Ex: Remboursement...',
                            prefixIcon: Icons.edit_note_rounded,
                          ),
                          
                          const SizedBox(height: 32),
                          _buildFeeSummary(),
                        ],
                      ),
                    ),
                  ),
                  
                  // Action button
                  Container(
                    padding: EdgeInsets.fromLTRB(
                        24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: const Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: BeogoButton(
                      label: 'Confirmer le virement',
                      isLoading: _isProcessing,
                      onPressed: _amountController.text.isNotEmpty && 
                              (double.tryParse(_amountController.text.replaceAll(' ', '')) ?? 0) >= AppConstants.minBankTransfer &&
                              (double.tryParse(_amountController.text.replaceAll(' ', '')) ?? 0) <= balance
                          ? _processTransfer
                          : null,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildNoAccounts(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.account_balance_rounded,
                  size: 40, color: AppColors.warning),
            ),
            const SizedBox(height: 24),
            Text('Aucun compte vérifié',
                style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Text(
                'Vous n\'avez aucun compte bancaire vérifié pour effectuer un virement. Liez un compte bancaire depuis les paramètres.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            BeogoButton(
              label: 'Lier un compte',
              onPressed: () => context.push('/bank-accounts/add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceCard(double balance) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Depuis',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary)),
                Text('Mon Compte Beogo',
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Solde',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.textSecondary)),
              Text(AppFormatters.formatAmount(balance),
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard() {
    return GestureDetector(
      onTap: _showAccountSelector,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            if (_selectedAccount != null) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(_selectedAccount!.bankLogo,
                      style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vers',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary)),
                    Text(_selectedAccount!.bankName,
                        style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary)),
                    Text(_selectedAccount!.maskedAccountNumber,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary),
            ] else ...[
              const Expanded(
                child: Center(child: CircularProgressIndicator()),
              )
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeeSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Frais de virement',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textSecondary)),
              Text(AppFormatters.formatAmount(AppConstants.bankTransferFee),
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Délai estimé',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textSecondary)),
              Text(AppConstants.bankTransferDelay,
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}
