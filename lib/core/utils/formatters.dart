import 'package:intl/intl.dart';

/// Utilitaires de formatage pour BEOGO
class AppFormatters {
  AppFormatters._();

  // ─── Currency ────────────────────────────────────────
  static final _currencyFormat = NumberFormat('#,##0', 'fr_FR');
  static final _currencyFullFormat = NumberFormat('#,##0.00', 'fr_FR');

  /// Formate un montant en FCFA : 125 000 FCFA
  static String formatAmount(double amount) {
    return '${_currencyFormat.format(amount)} FCFA';
  }

  /// Formate un montant compact : 125 000 FCFA
  static String formatAmountCompact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M FCFA';
    } else if (amount >= 1000) {
      return '${_currencyFormat.format(amount / 1000)}K FCFA';
    }
    return '${_currencyFormat.format(amount)} FCFA';
  }

  /// Formate sans la devise : 125 000
  static String formatNumber(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Formate avec décimales : 125 000,00 FCFA
  static String formatAmountFull(double amount) {
    return '${_currencyFullFormat.format(amount)} FCFA';
  }

  // ─── Percentage ──────────────────────────────────────
  /// Formate un pourcentage : 12,5%
  static String formatPercent(double value) {
    return '${value.toStringAsFixed(1)}%';
  }

  /// Formate un taux annuel : 8,5% / an
  static String formatRate(double rate) {
    return '${rate.toStringAsFixed(1)}% / an';
  }

  // ─── Dates ───────────────────────────────────────────
  static final _dateFormat = DateFormat('dd MMM yyyy', 'fr_FR');
  static final _dateTimeFormat = DateFormat('dd MMM yyyy • HH:mm', 'fr_FR');
  static final _shortDateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _monthYearFormat = DateFormat('MMMM yyyy', 'fr_FR');
  static final _timeFormat = DateFormat('HH:mm', 'fr_FR');

  /// dd MMM yyyy → 12 Avr 2025
  static String formatDate(DateTime date) => _dateFormat.format(date);

  /// dd MMM yyyy • HH:mm → 12 Avr 2025 • 14:30
  static String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

  /// dd/MM/yyyy → 12/04/2025
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  /// MMMM yyyy → Avril 2025
  static String formatMonthYear(DateTime date) => _monthYearFormat.format(date);

  /// HH:mm → 14:30
  static String formatTime(DateTime date) => _timeFormat.format(date);

  /// Durée relative en français
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}';
    if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return 'Il y a $months mois';
    }
    final years = (diff.inDays / 365).floor();
    return 'Il y a $years an${years > 1 ? 's' : ''}';
  }

  // ─── Phone ───────────────────────────────────────────
  /// Formate un numéro BF : +226 07 12 34 56
  static String formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 11 && digits.startsWith('226')) {
      final local = digits.substring(3);
      return '+226 ${local.substring(0, 2)} ${local.substring(2, 4)} ${local.substring(4, 6)} ${local.substring(6)}';
    }
    if (digits.length == 8) {
      return '+226 ${digits.substring(0, 2)} ${digits.substring(2, 4)} ${digits.substring(4, 6)} ${digits.substring(6)}';
    }
    return phone;
  }

  // ─── Account Number ──────────────────────────────────
  /// Masque le numéro de compte : BF****6789
  static String maskAccountNumber(String accountNumber) {
    if (accountNumber.length <= 6) return accountNumber;
    return '${accountNumber.substring(0, 2)}****${accountNumber.substring(accountNumber.length - 4)}';
  }

  // ─── Duration ────────────────────────────────────────
  /// Formate une durée en jours/mois
  static String formatDuration(int days) {
    if (days < 30) return '$days jour${days > 1 ? 's' : ''}';
    if (days < 365) {
      final months = (days / 30).round();
      return '$months mois';
    }
    final years = (days / 365).round();
    return '$years an${years > 1 ? 's' : ''}';
  }

  /// Durée en mois
  static String formatMonths(int months) {
    if (months < 12) return '$months mois';
    final years = months ~/ 12;
    final rem = months % 12;
    if (rem == 0) return '$years an${years > 1 ? 's' : ''}';
    return '$years an${years > 1 ? 's' : ''} $rem mois';
  }

  // ─── SafeLock Rate ───────────────────────────────────
  /// Calcule le taux SafeLock selon la durée
  static double getSafeLockRate(int days) {
    if (days >= 365) return 10.0;
    if (days >= 270) return 9.0;
    if (days >= 180) return 8.0;
    if (days >= 90) return 7.0;
    if (days >= 60) return 6.0;
    return 5.0;
  }

  /// Calcule les gains SafeLock
  static double calculateSafeLockGains(double principal, int days) {
    final rate = getSafeLockRate(days) / 100;
    return principal * rate * days / 365;
  }

  // ─── Progress ────────────────────────────────────────
  static String formatProgress(double current, double target) {
    final percent = target > 0 ? (current / target * 100).clamp(0, 100) : 0.0;
    return '${percent.toStringAsFixed(0)}%';
  }
}

/// Validateurs de formulaires
class AppValidators {
  AppValidators._();

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email requis';
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) return 'Email invalide';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Téléphone requis';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) return 'Numéro invalide';
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Mot de passe requis';
    if (value.length < 8) return 'Minimum 8 caractères';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Au moins une majuscule';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Au moins un chiffre';
    return null;
  }

  static String? validatePin(String? value) {
    if (value == null || value.isEmpty) return 'PIN requis';
    if (value.length != 4) return 'Le PIN doit avoir 4 chiffres';
    if (!RegExp(r'^\d{4}$').hasMatch(value)) return 'PIN invalide';
    return null;
  }

  static String? validateAmount(String? value, {double min = 0}) {
    if (value == null || value.isEmpty) return 'Montant requis';
    final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '');
    final amount = double.tryParse(cleaned);
    if (amount == null) return 'Montant invalide';
    if (amount < min) return 'Minimum ${AppFormatters.formatAmount(min)}';
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Champ requis';
    if (value.length < 2) return 'Minimum 2 caractères';
    return null;
  }

  static String? validateRequired(String? value, [String? label]) {
    if (value == null || value.trim().isEmpty) return '${label ?? 'Champ'} requis';
    return null;
  }
}
