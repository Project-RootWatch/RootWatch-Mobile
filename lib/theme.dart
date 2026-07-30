import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Mirrors RootWatch-FrontEnd/src/theme.css so the mobile app and the web
/// dashboard read as the same product. Keep these two files in sync by hand
/// if the palette changes — there's no shared source between the two repos.
class AppColors {
  static const bg = Color(0xFF0C0906);
  static const surface = Color(0xFF171209);
  static const surface2 = Color(0xFF1F1810);
  static const border = Color(0x29F2B450); // rgba(242,180,80,0.16)
  static const borderStrong = Color(0x52F2B450); // rgba(242,180,80,0.32)

  static const textPrimary = Color(0xFFF6F0E4);
  static const textSecondary = Color(0xFFB4A689);
  static const textMuted = Color(0xFF7A6F5A);

  static const accent = Color(0xFFF2A93C);
  static const accentStrong = Color(0xFFF7BD63);
  static const accentSoft = Color(0x1FF2A93C); // 12% opacity

  static const statusGood = Color(0xFF22C55E);
  static const statusGoodSoft = Color(0x1F22C55E);
  static const statusWarning = Color(0xFFF2A93C);
  static const statusWarningSoft = Color(0x1FF2A93C);
  static const statusSerious = Color(0xFFEF8354);
  static const statusSeriousSoft = Color(0x1FEF8354);
  static const statusCritical = Color(0xFFEF4444);
  static const statusCriticalSoft = Color(0x1FEF4444);

  static Color statusColor(String level) {
    switch (level) {
      case 'good':
        return statusGood;
      case 'warning':
        return statusWarning;
      case 'serious':
        return statusSerious;
      case 'critical':
        return statusCritical;
      default:
        return statusGood;
    }
  }

  static Color statusSoft(String level) {
    switch (level) {
      case 'good':
        return statusGoodSoft;
      case 'warning':
        return statusWarningSoft;
      case 'serious':
        return statusSeriousSoft;
      case 'critical':
        return statusCriticalSoft;
      default:
        return statusGoodSoft;
    }
  }
}

/// Three type roles, same as the web: a display face for headings/numbers,
/// a monospace face for technical labels, and Noto Sans Sinhala for advisory
/// / plant-health prose. google_fonts fetches + caches these at runtime
/// instead of us bundling font files as assets — simpler to set up, at the
/// cost of needing network on first load. Bundling as assets is the more
/// "production-correct" choice (works fully offline from install) — worth
/// switching to before a real app store release.
class AppFonts {
  static TextStyle display({double size = 16, FontWeight weight = FontWeight.w700, Color? color}) {
    return GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color ?? AppColors.textPrimary);
  }

  static TextStyle mono({double size = 11, FontWeight weight = FontWeight.w500, Color? color}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: 0.6,
      color: color ?? AppColors.textMuted,
    );
  }

  static TextStyle sinhala({double size = 14, FontWeight weight = FontWeight.w400, Color? color, double? height}) {
    return GoogleFonts.notoSansSinhala(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color ?? AppColors.textPrimary,
    );
  }

  static TextStyle sans({double size = 14, FontWeight weight = FontWeight.w400, Color? color}) {
    return GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color ?? AppColors.textPrimary);
  }
}

const kRadiusCard = 14.0;
const kRadiusControl = 10.0;

final appTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.bg,
  colorScheme: ColorScheme.dark(
    surface: AppColors.bg,
    primary: AppColors.accent,
  ),
  fontFamily: GoogleFonts.inter().fontFamily,
);
