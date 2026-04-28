import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/beogo_widgets.dart';
import '../../providers/account_provider.dart';
import '../../models/transaction_model.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _selectedType = 'all';

  final _filters = [
    {'id': 'all', 'label': 'Tout'},
    {'id': 'deposit', 'label': 'Dépôts'},
    {'id': 'withdrawal', 'label': 'Retraits'},
    {'id': 'interest', 'label': 'Intérêts'},
    {'id': 'investmentBuy', 'label': 'Investissements'},
    {'id': 'goalSave', 'label': 'Objectifs'},
  ];

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export PDF en cours...')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final filter = _filters[i];
                final isSelected = _selectedType == filter['id'];
                return FilterChip(
                  label: Text(filter['label']!),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedType = filter['id']!);
                    account.setFilterType(filter['id']!);
                  },
                  selectedColor: AppColors.primarySurface,
                  checkmarkColor: AppColors.primary,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: account.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary))
                : account.transactions.isEmpty
                    ? const EmptyState(
                        emoji: '📋',
                        title: 'Aucune transaction',
                        subtitle: 'Vos transactions apparaîtront ici',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: account.transactions.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final txn = account.transactions[i];
                          return TransactionTile(
                            transaction: txn,
                            onTap: () => _showDetail(context, txn),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, TransactionModel txn) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TransactionDetailSheet(transaction: txn),
    );
  }
}

class _TransactionDetailSheet extends StatelessWidget {
  final TransactionModel transaction;
  const _TransactionDetailSheet({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final color = isCredit ? AppColors.success : AppColors.error;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: color, size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${isCredit ? '+' : '-'} ${AppFormatters.formatAmount(transaction.amount)}',
            style: GoogleFonts.poppins(
                fontSize: 28, fontWeight: FontWeight.bold, color: color),
          ),
          Text(transaction.description,
              style: GoogleFonts.poppins(
                  fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          _DetailRow('Référence', transaction.reference),
          _DetailRow('Date', AppFormatters.formatDateTime(transaction.createdAt)),
          if (transaction.fee > 0)
            _DetailRow('Frais', AppFormatters.formatAmount(transaction.fee)),
          _DetailRow('Solde après', AppFormatters.formatAmount(transaction.balanceAfter)),
          _DetailRow('Statut', transaction.statusLabel),
          _DetailRow('Type', transaction.typeLabel),
          const SizedBox(height: 24),
          StatusBadge(
            label: transaction.statusLabel,
            color: transaction.status == TransactionStatus.completed
                ? AppColors.success
                : AppColors.warning,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
