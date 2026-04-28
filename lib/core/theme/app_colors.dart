import 'package:flutter/material.dart';

/// Palette de couleurs BEOGO
/// Vert forêt = confiance & croissance
/// Or = richesse & succès financier
class AppColors {
  AppColors._();

  // ─── Primary ─────────────────────────────────────────
  static const Color primary = Color(0xFF2D9F5D);
  static const Color primaryDark = Color(0xFF1F7A45);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color primarySurface = Color(0xFFE8F5EE);

  // ─── Secondary (Or/Gold) ─────────────────────────────
  static const Color secondary = Color(0xFFFFB300);
  static const Color secondaryDark = Color(0xFFFF8F00);
  static const Color secondaryLight = Color(0xFFFFD54F);
  static const Color secondarySurface = Color(0xFFFFF8E1);

  // ─── Status ──────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  static const Color infoDark = Color(0xFF1565C0);

  // ─── Investment ───────────────────────────────────────
  static const Color investOrange = Color(0xFFE65100);
  static const Color investOrangeDark = Color(0xFFBF360C);

  // ─── Surfaces & Backgrounds ──────────────────────────
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF8F9FA);
  static const Color overlay = Color(0x0A000000);

  // ─── Text ────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFF212121);

  // ─── Borders ─────────────────────────────────────────
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFF5F5F5);

  // ─── Risk Levels ─────────────────────────────────────
  static const Color riskLow = Color(0xFF4CAF50);
  static const Color riskMedium = Color(0xFFFF9800);
  static const Color riskHigh = Color(0xFFF44336);

  // ─── Sector Colors ───────────────────────────────────
  static const Color sectorAgriculture = Color(0xFF8BC34A);
  static const Color sectorBTP = Color(0xFF795548);
  static const Color sectorEnergie = Color(0xFFFFEB3B);
  static const Color sectorPME = Color(0xFF2196F3);
  static const Color sectorTech = Color(0xFF9C27B0);
  static const Color sectorTextile = Color(0xFFE91E63);
  static const Color sectorMines = Color(0xFF607D8B);
  static const Color sectorTransport = Color(0xFF00BCD4);

  // ─── Gradients ───────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2D9F5D), Color(0xFF1F7A45)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF2D9F5D), Color(0xFF145A32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFB300), Color(0xFFFF8F00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF2D9F5D), Color(0xFF0D5C31)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Helpers ─────────────────────────────────────────
  static Color withAlpha(Color color, double opacity) =>
      color.withValues(alpha: opacity);

  static Color sectorColor(String sector) {
    switch (sector.toLowerCase()) {
      case 'agriculture':
        return sectorAgriculture;
      case 'btp':
        return sectorBTP;
      case 'energie':
        return sectorEnergie;
      case 'pme':
        return sectorPME;
      case 'tech':
        return sectorTech;
      case 'textile':
        return sectorTextile;
      case 'mines':
        return sectorMines;
      case 'transport':
        return sectorTransport;
      default:
        return primary;
    }
  }

  static Color riskColor(String risk) {
    switch (risk.toLowerCase()) {
      case 'faible':
        return riskLow;
      case 'modere':
      case 'modéré':
        return riskMedium;
      case 'fort':
        return riskHigh;
      default:
        return riskMedium;
    }
  }
}
