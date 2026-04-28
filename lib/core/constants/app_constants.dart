/// Constantes globales de l'application BEOGO
class AppConstants {
  AppConstants._();

  // ─── App Info ────────────────────────────────────────
  static const String appName = 'BEOGO';
  static const String appTagline = "Votre argent, votre avenir";
  static const String appVersion = '1.0.0';
  static const String currency = 'FCFA';
  static const String currencyCode = 'XOF';
  static const String countryCode = 'BF';
  static const String apiUrl = 'http://192.168.100.107:3000/api'; // Computer's local IP for physical device connection

  // ─── Financial Limits ────────────────────────────────
  static const double minDeposit = 500;
  static const double maxDeposit = 5000000;
  static const double minWithdrawal = 1000;
  static const double maxWithdrawal = 2000000;
  static const double withdrawalFee = 100;
  static const double minSafeLock = 10000;
  static const int minSafeLockDays = 30;
  static const int maxSafeLockDays = 365;
  static const double safeLockEarlyUnlockPenalty = 0.05; // 5%
  static const double kycRequiredAmount = 100000;

  // ─── Interest Rates ──────────────────────────────────
  static const double savingsRate = 0.05; // 5% annuel
  // SafeLock rates par durée
  static const Map<int, double> safeLockRates = {
    30: 0.05,
    60: 0.06,
    90: 0.07,
    180: 0.08,
    270: 0.09,
    365: 0.10,
  };

  // ─── Referral ────────────────────────────────────────
  static const double referralBonus = 1000; // FCFA
  static const double referredBonus = 1000; // FCFA

  // ─── Auth ────────────────────────────────────────────
  static const int otpLength = 6;
  static const int pinLength = 4;
  static const int maxLoginAttempts = 5;
  static const int sessionTimeoutMinutes = 15;
  static const int otpExpiryMinutes = 5;

  // ─── Storage Keys ────────────────────────────────────
  static const String keyAuthToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserData = 'user_data';
  static const String keyOnboardingSeen = 'onboarding_seen';
  static const String keyPin = 'app_pin';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyLanguage = 'app_language';
  static const String keyDarkMode = 'dark_mode';
  static const String keyNotificationsEnabled = 'notifications_enabled';

  // ─── Account Number Format ───────────────────────────
  static const String accountPrefix = 'BF';

  // ─── Transaction Reference Format ────────────────────
  static const String txnPrefix = 'TXN';

  // ─── Mobile Money Providers ──────────────────────────
  static const List<Map<String, String>> mobileMoneyProviders = [
    {
      'id': 'orange_money',
      'name': 'Orange Money',
      'prefix': '+226 07',
      'color': '#FF6600',
      'logo': '🟠',
    },
    {
      'id': 'moov_money',
      'name': 'Moov Money',
      'prefix': '+226 01',
      'color': '#00A86B',
      'logo': '🟢',
    },
    {
      'id': 'coris_money',
      'name': 'Coris Money',
      'prefix': '+226 25',
      'color': '#003087',
      'logo': '🔵',
    },
  ];

  // ─── Bank Providers (Burkina Faso) ───────────────────
  static const double bankTransferFee = 500; // FCFA
  static const double minBankTransfer = 5000;
  static const double maxBankTransfer = 10000000;
  static const String bankTransferDelay = '24-48h';

  static const List<Map<String, String>> bankProviders = [
    {
      'id': 'coris_bank',
      'name': 'Coris Bank International',
      'short': 'Coris Bank',
      'color': '#003087',
      'logo': '🏦',
      'swift': 'CBIBFAB',
    },
    {
      'id': 'uba_burkina',
      'name': 'United Bank for Africa',
      'short': 'UBA Burkina',
      'color': '#D71920',
      'logo': '🔴',
      'swift': 'UNAFBFBF',
    },
    {
      'id': 'boa_burkina',
      'name': 'Bank of Africa Burkina',
      'short': 'BOA Burkina',
      'color': '#00529B',
      'logo': '🌍',
      'swift': 'AFRIBFBF',
    },
    {
      'id': 'sgbf',
      'name': 'Société Générale Burkina Faso',
      'short': 'SGBF',
      'color': '#E60028',
      'logo': '🟥',
      'swift': 'SGBFBFBF',
    },
    {
      'id': 'ecobank',
      'name': 'Ecobank Burkina Faso',
      'short': 'Ecobank',
      'color': '#003D6B',
      'logo': '🌐',
      'swift': 'ECOCCFBF',
    },
    {
      'id': 'biciab',
      'name': 'BICIA-B (BNP Paribas)',
      'short': 'BICIA-B',
      'color': '#00915A',
      'logo': '💚',
      'swift': 'BICIABFB',
    },
    {
      'id': 'banque_atlantique',
      'name': 'Banque Atlantique Burkina',
      'short': 'Banque Atlantique',
      'color': '#0072BC',
      'logo': '🔷',
      'swift': 'ATALBFBF',
    },
    {
      'id': 'bsic',
      'name': 'BSIC Burkina Faso',
      'short': 'BSIC',
      'color': '#8B4513',
      'logo': '🟤',
      'swift': 'BSICBFBF',
    },
  ];

  // ─── Languages ───────────────────────────────────────
  static const List<Map<String, String>> languages = [
    {'code': 'fr', 'name': 'Français', 'flag': '🇫🇷'},
    {'code': 'moore', 'name': 'Mooré', 'flag': '🇧🇫'},
    {'code': 'dioula', 'name': 'Dioula', 'flag': '🇧🇫'},
  ];

  // ─── Goal Categories ─────────────────────────────────
  static const List<Map<String, dynamic>> goalCategories = [
    {'id': 'wedding', 'name': 'Mariage', 'emoji': '💍', 'color': 0xFFE91E63},
    {'id': 'education', 'name': 'Études', 'emoji': '📚', 'color': 0xFF2196F3},
    {'id': 'travel', 'name': 'Voyage', 'emoji': '✈️', 'color': 0xFF00BCD4},
    {'id': 'business', 'name': 'Business', 'emoji': '💼', 'color': 0xFFFF9800},
    {'id': 'emergency', 'name': 'Urgence', 'emoji': '🏥', 'color': 0xFFF44336},
    {'id': 'gadget', 'name': 'Gadget', 'emoji': '📱', 'color': 0xFF9C27B0},
    {'id': 'real_estate', 'name': 'Immobilier', 'emoji': '🏠', 'color': 0xFF795548},
    {'id': 'other', 'name': 'Autre', 'emoji': '🎯', 'color': 0xFF607D8B},
  ];

  // ─── Sector Emojis ───────────────────────────────────
  static const Map<String, String> sectorEmojis = {
    'agriculture': '🌾',
    'btp': '🏗️',
    'energie': '⚡',
    'pme': '🏪',
    'tech': '💻',
    'textile': '👗',
    'mines': '⛏️',
    'transport': '🚛',
  };

  // ─── Auto Save Frequencies ───────────────────────────
  static const List<Map<String, String>> autoSaveFrequencies = [
    {'id': 'daily', 'label': 'Quotidien', 'sublabel': 'Chaque jour'},
    {'id': 'weekly', 'label': 'Hebdomadaire', 'sublabel': 'Chaque semaine'},
    {'id': 'monthly', 'label': 'Mensuel', 'sublabel': 'Chaque mois'},
  ];

  // ─── Days of Week ────────────────────────────────────
  static const List<String> weekDays = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];

  // ─── Dividend Frequencies ────────────────────────────
  static const Map<String, String> dividendFrequencies = {
    'mensuelle': 'Mensuelle',
    'trimestrielle': 'Trimestrielle',
    'semestrielle': 'Semestrielle',
    'annuelle': 'Annuelle',
    'a_echeance': 'À l\'échéance',
  };

  // ─── SafeLock Duration Presets ────────────────────────
  static const List<Map<String, dynamic>> safeLockDurations = [
    {'days': 30,  'label': '1 mois',   'rate': 5.0},
    {'days': 60,  'label': '2 mois',   'rate': 6.0},
    {'days': 90,  'label': '3 mois',   'rate': 7.0},
    {'days': 180, 'label': '6 mois',   'rate': 8.0},
    {'days': 270, 'label': '9 mois',   'rate': 9.0},
    {'days': 365, 'label': '12 mois',  'rate': 10.0},
  ];

  /// Retourne le taux d'intérêt SafeLock selon la durée en jours
  static double getSafeLockRate(int days) {
    if (days >= 365) return 10.0;
    if (days >= 270) return 9.0;
    if (days >= 180) return 8.0;
    if (days >= 90)  return 7.0;
    if (days >= 60)  return 6.0;
    return 5.0;
  }
}
