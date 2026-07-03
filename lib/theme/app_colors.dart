import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ═══════════════════════════════════════
  //  ORIGINAL TOKENS (backward compat)
  // ═══════════════════════════════════════
  static const Color primary = Color(0xFFD4760A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFFFF3E0);
  static const Color onPrimaryContainer = Color(0xFF5C2E00);

  static const Color secondary = Color(0xFFFED65B);
  static const Color onSecondary = Color(0xFF5C2E00);
  static const Color secondaryContainer = Color(0xFFFFF4D4);
  static const Color onSecondaryContainer = Color(0xFF735C00);

  static const Color tertiary = Color(0xFF6B9C89);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFDCECE4);
  static const Color onTertiaryContainer = Color(0xFF143B2C);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF410002);

  static const Color background = Color(0xFFF7F8FA);
  static const Color onBackground = Color(0xFF1A2321);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A2321);
  static const Color surfaceVariant = Color(0xFFE0E5E2);
  static const Color onSurfaceVariant = Color(0xFF404945);

  static const Color outline = Color(0xFF707975);
  static const Color outlineVariant = Color(0xFFBFC9C4);

  static const Color inverseSurface = Color(0xFF2E312F);
  static const Color onInverseSurface = Color(0xFFF0F1EE);
  static const Color inversePrimary = Color(0xFFFFB74D);

  static const Color surfaceTint = Color(0xFFD4760A);
  static const Color surfaceDim = Color(0xFFD7DBD8);
  static const Color surfaceBright = Color(0xFFF7FAFA);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF1F5F2);
  static const Color surfaceContainer = Color(0xFFECEFEA);
  static const Color surfaceContainerHigh = Color(0xFFE6EAE4);
  static const Color surfaceContainerHighest = Color(0xFFE0E4DF);

  static const Color gold = Color(0xFFFED65B);
  static const Color cream = Color(0xFFFFFBF0);
  static const Color darkGreen = Color(0xFFD4760A);
  static const Color lightGreen = Color(0xFFFFF3E0);
  static const Color brandTvGreen = Color(0xFF388E3C);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF0288D1);
  static const Color scrimDark = Color(0x99000000);
  static const Color scrimLight = Color(0x33FFFFFF);

  // Fixed dim variants (used by screens)
  static const Color primaryFixedDim = Color(0xFFFFCC80);
  static const Color secondaryFixedDim = Color(0xFFE9C349);

  // ═══════════════════════════════════════
  //  PREMIUM DARK THEME TOKENS
  // ═══════════════════════════════════════
  // Backgrounds
  static const Color bgBase = Color(0xFF0A0A0F);
  static const Color bgElevated = Color(0xFF111118);
  static const Color bgSurface = Color(0xFF16161F);
  static const Color bgOverlay = Color(0xFF1C1C28);

  // Glass
  static const Color glassBg = Color(0x0DFFFFFF);
  static const Color glassBorder = Color(0x1AFFFFFF);
  static const Color glassHighlight = Color(0x0FFFFFFF);

  // Text
  static const Color textPrimary = Color(0xF2FFFFFF);
  static const Color textSecondary = Color(0x99FFFFFF);
  static const Color textMuted = Color(0x59FFFFFF);
  static const Color textDisabled = Color(0x33FFFFFF);

  // Accent (Warm Amber — Islamic gold)
  static const Color accent500 = Color(0xFFD4760A);
  static const Color accent400 = Color(0xFFE8943A);
  static const Color accent300 = Color(0xFFF5B564);
  static const Color accentGlow = Color(0x4DD4760A);

  // Gold glow
  static const Color goldGlow = Color(0x4DFED65B);

  // Premium status
  static const Color premiumSuccess = Color(0xFF22C55E);
  static const Color premiumWarning = Color(0xFFF59E0B);
  static const Color premiumError = Color(0xFFEF4444);
  static const Color premiumInfo = Color(0xFF3B82F6);

  // Borders
  static const Color borderSubtle = Color(0x0FFFFFFF);
  static const Color borderDefault = Color(0x1AFFFFFF);
  static const Color borderStrong = Color(0x2EFFFFFF);

  // ═══════════════════════════════════════
  //  PREMIUM LIGHT THEME TOKENS
  // ═══════════════════════════════════════
  static const Color lightBgBase = Color(0xFFF8F8FC);
  static const Color lightBgElevated = Color(0xFFFFFFFF);
  static const Color lightBgSurface = Color(0xFFF0F0F6);
  static const Color lightBgOverlay = Color(0xFFEAEAF2);
  static const Color lightGlassBg = Color(0xE6FFFFFF);
  static const Color lightGlassBorder = Color(0x14000000);
  static const Color lightTextPrimary = Color(0xE6000000);
  static const Color lightTextSecondary = Color(0x8C000000);
  static const Color lightTextMuted = Color(0x59000000);
  static const Color lightBorderSubtle = Color(0x0D000000);
  static const Color lightBorderDefault = Color(0x14000000);
  static const Color lightBorderStrong = Color(0x24000000);

  // ═══════════════════════════════════════
  //  HELPERS
  // ═══════════════════════════════════════
  static Color surfaceLowestCtx(BuildContext context) =>
      _byBrightness(context, const Color(0xFF0A0A0F), const Color(0xFFFFFFFF));
  static Color surfaceLowCtx(BuildContext context) =>
      _byBrightness(context, const Color(0xFF111118), const Color(0xFFF5F5FA));
  static Color surfaceCtx(BuildContext context) =>
      _byBrightness(context, const Color(0xFF16161F), const Color(0xFFF0F0F6));
  static Color surfaceHighCtx(BuildContext context) =>
      _byBrightness(context, const Color(0xFF1C1C28), const Color(0xFFE8E8F0));

  static Color _byBrightness(BuildContext context, Color dark, Color light) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
