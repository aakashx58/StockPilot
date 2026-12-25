import 'package:flutter/material.dart';

/// Single source of truth for every colour in StockPilot.
///
/// Palette derived from `assets/images/logo.png`:
/// - navy `#011957`
/// - mid blue `#0136B6`
/// - bright blue `#0661F9`
/// - azure `#0B81FC`
///
/// Rules:
/// - **No colour literals (`Color(0x...)`) or `Colors.*` outside this file.**
/// - Material roles (`text`, `surface`, `border`, `primary`, ...) come from
///   [lightScheme] / [darkScheme] exposed through
///   `Theme.of(context).colorScheme`.
/// - App-specific roles (brand gradient, status colours, rating star, avatar
///   accents, shadows, image scrim) come from [AppColors.of] or
///   [accentPalette].
/// - Alpha and tinted variants are pre-defined tokens in this file (for
///   example [primarySoft] or [onBrandTint]). Never call `withValues`,
///   `withOpacity` or colour computation methods outside this file — add a
///   semantic token here instead and consume it through [AppColors.of] or a
///   static token.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.brandPrimary,
    required this.brandSecondary,
    required this.brandTertiary,
    required this.onBrand,
    required this.onBrandMuted,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceMutedSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.border,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderFocused,
    required this.divider,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.rating,
    required this.primarySoft,
    required this.secondarySoft,
    required this.tertiarySoft,
    required this.successSoft,
    required this.warningSoft,
    required this.dangerSoft,
    required this.infoSoft,
    required this.ratingSoft,
    required this.secondaryGlow,
    required this.tertiaryMuted,
    required this.shadow,
    required this.scrim,
    required this.imageScrim,
  });

  final Brightness brightness;

  /// Logo palette constants (brand surfaces keep these in light and dark).
  static const Color logoNavy = Color(0xFF011957);
  static const Color logoBlue = Color(0xFF0136B6);
  static const Color logoBright = Color(0xFF0661F9);
  static const Color logoAzure = Color(0xFF0B81FC);

  /// Pre-tinted logo tokens (no runtime colour math outside this file).
  static const Color logoBlueSoft = Color(0x240136B6);
  static const Color logoBlueMuted = Color(0xA60136B6);
  static const Color logoAzureGlow = Color(0x380B81FC);
  static const Color logoNavySoft = Color(0x38011957);
  static const Color logoNavyShadow = Color(0x59011957);

  /// White overlay tokens for content on top of the brand gradient.
  static const Color onBrandFaint = Color(0x14FFFFFF);
  static const Color onBrandTint = Color(0x21FFFFFF);
  static const Color onBrandTintStrong = Color(0x2EFFFFFF);
  static const Color onBrandBorder = Color(0x40FFFFFF);
  static const Color onBrandMutedFill = Color(0x52FFFFFF);
  static const Color onBrandDisabled = Color(0xB3FFFFFF);

  /// Transparent token used instead of `Colors.transparent`.
  static const Color transparent = Color(0x00000000);

  /// General accent palette (category tiles, avatars, badges).
  static const List<Color> accentPalette = [
    Color(0xFF0661F9),
    Color(0xFF0B81FC),
    Color(0xFF0EA5E9),
    Color(0xFF14B8A6),
    Color(0xFF3B82F6),
    Color(0xFF5B6CFF),
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
  ];

  /// Stable accent palette for user avatars (alias of [accentPalette]).
  static const List<Color> avatarPalette = accentPalette;

  /// Pre-tinted accent tokens aligned by index with [accentPalette] (14%).
  static const List<Color> accentSoftPalette = [
    Color(0x240661F9),
    Color(0x240B81FC),
    Color(0x240EA5E9),
    Color(0x2414B8A6),
    Color(0x243B82F6),
    Color(0x245B6CFF),
    Color(0x2438BDF8),
    Color(0x24818CF8),
  ];

  /// Pre-tinted avatar backgrounds aligned by index with [avatarPalette] (16%).
  static const List<Color> avatarSoftPalette = [
    Color(0x290661F9),
    Color(0x290B81FC),
    Color(0x290EA5E9),
    Color(0x2914B8A6),
    Color(0x293B82F6),
    Color(0x295B6CFF),
    Color(0x2938BDF8),
    Color(0x29818CF8),
  ];

  /// Branding colours: interactive primary, azure secondary and deep blue.
  final Color brandPrimary;
  final Color brandSecondary;
  final Color brandTertiary;

  /// Text/icons rendered on top of the brand gradient.
  final Color onBrand;
  final Color onBrandMuted;

  /// Scaffold / page background.
  final Color background;

  /// Cards, sheets, dialogs and inputs.
  final Color surface;
  final Color surfaceMuted;

  /// Soft surface tint for inputs, thumbnails and placeholders.
  final Color surfaceMutedSubtle;

  /// Typography hierarchy (text).
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  /// Borders and dividers.
  final Color border;
  final Color borderSubtle;
  final Color borderStrong;
  final Color borderFocused;
  final Color divider;

  /// Feedback / status colours and their pre-tinted soft backgrounds.
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;
  final Color successSoft;
  final Color warningSoft;
  final Color dangerSoft;
  final Color infoSoft;

  /// Brand tint tokens derived from the logo palette.
  final Color primarySoft;
  final Color secondarySoft;
  final Color tertiarySoft;

  /// Rating star colour and its soft background.
  final Color rating;
  final Color ratingSoft;

  /// Decorative glow for onboarding artwork on the brand gradient.
  final Color secondaryGlow;

  /// Muted brand-tertiary text used inside onboarding illustration cards.
  final Color tertiaryMuted;

  /// Card shadows, modal scrims and scrims laid over product photography.
  final Color shadow;
  final Color scrim;

  /// Bottom-up dark overlay placed on product photography so
  /// [onBrand] text stays readable in both themes.
  final Color imageScrim;

  /// Stock badge colours (derived from the feedback tokens).
  Color get stockIn => success;
  Color get stockLow => warning;
  Color get stockOut => danger;

  /// Resolves the pre-tinted soft background token for a brand or status
  /// colour. Keeps tint math centralized so callers never transform colours.
  Color softTintFor(Color color) {
    if (color == brandPrimary) return primarySoft;
    if (color == brandSecondary) return secondarySoft;
    if (color == brandTertiary) return tertiarySoft;
    if (color == success) return successSoft;
    if (color == warning) return warningSoft;
    if (color == danger) return dangerSoft;
    if (color == info) return infoSoft;
    if (color == rating) return ratingSoft;
    return surfaceMuted;
  }

  /// Deep brand gradient (navy -> mid blue -> bright blue) used on auth,
  /// onboarding, splash and promotional surfaces. Always pairs with
  /// [onBrand] text in both themes.
  List<Color> get brandGradient => const [logoNavy, logoBlue, logoBright];

  /// Brighter azure brand gradient for hero/banner accents.
  List<Color> get brandAccentGradient =>
      const [logoBlue, logoBright, logoAzure];

  // ---------------------------------------------------------------------------
  // Light tokens
  // ---------------------------------------------------------------------------
  static const AppColors light = AppColors(
    brightness: Brightness.light,
    brandPrimary: Color(0xFF0661F9),
    brandSecondary: Color(0xFF0B81FC),
    brandTertiary: Color(0xFF0136B6),
    onBrand: Color(0xFFFFFFFF),
    onBrandMuted: Color(0xD9FFFFFF),
    background: Color(0xFFF4F7FD),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEAF1FC),
    surfaceMutedSubtle: Color(0x73EAF1FC),
    textPrimary: Color(0xFF071630),
    textSecondary: Color(0xFF45587A),
    textDisabled: Color(0xFF8B9BB8),
    border: Color(0xFFD5E0F2),
    borderSubtle: Color(0x80D5E0F2),
    borderStrong: Color(0xFFA9BBD9),
    borderFocused: Color(0xFF0661F9),
    divider: Color(0xFFE1E9F6),
    success: Color(0xFF0F8A4E),
    warning: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    info: Color(0xFF0369A1),
    rating: Color(0xFFF59E0B),
    primarySoft: Color(0x240661F9),
    secondarySoft: Color(0x240B81FC),
    tertiarySoft: Color(0x240136B6),
    successSoft: Color(0x240F8A4E),
    warningSoft: Color(0x24B45309),
    dangerSoft: Color(0x24DC2626),
    infoSoft: Color(0x240369A1),
    ratingSoft: Color(0x24F59E0B),
    secondaryGlow: Color(0x470B81FC),
    tertiaryMuted: Color(0xA60136B6),
    shadow: Color(0x33011957),
    scrim: Color(0x66011A4D),
    imageScrim: Color(0xB3010F2E),
  );

  // ---------------------------------------------------------------------------
  // Dark tokens
  // ---------------------------------------------------------------------------
  static const AppColors dark = AppColors(
    brightness: Brightness.dark,
    brandPrimary: Color(0xFF7DB8FF),
    brandSecondary: Color(0xFF5CC2FF),
    brandTertiary: Color(0xFFA9C4FF),
    onBrand: Color(0xFFFFFFFF),
    onBrandMuted: Color(0xCCFFFFFF),
    // Neutral blackish charcoal surfaces (not pitch black, no navy cast).
    background: Color(0xFF0F0F11),
    surface: Color(0xFF18181B),
    surfaceMuted: Color(0xFF232327),
    surfaceMutedSubtle: Color(0x73232327),
    textPrimary: Color(0xFFF4F4F6),
    textSecondary: Color(0xFFB4B4BD),
    textDisabled: Color(0xFF74747E),
    border: Color(0xFF2E2E34),
    borderSubtle: Color(0x802E2E34),
    borderStrong: Color(0xFF46464E),
    borderFocused: Color(0xFF7DB8FF),
    divider: Color(0xFF27272C),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFFF8A8A),
    info: Color(0xFF5CC2FF),
    rating: Color(0xFFFBBF24),
    primarySoft: Color(0x247DB8FF),
    secondarySoft: Color(0x245CC2FF),
    tertiarySoft: Color(0x24A9C4FF),
    successSoft: Color(0x244ADE80),
    warningSoft: Color(0x24FBBF24),
    dangerSoft: Color(0x24FF8A8A),
    infoSoft: Color(0x245CC2FF),
    ratingSoft: Color(0x24FBBF24),
    secondaryGlow: Color(0x475CC2FF),
    tertiaryMuted: Color(0xA6A9C4FF),
    shadow: Color(0xB3000000),
    scrim: Color(0x99000000),
    imageScrim: Color(0xCC000000),
  );

  // ---------------------------------------------------------------------------
  // Material ColorSchemes built from the tokens above
  // ---------------------------------------------------------------------------
  static final ColorScheme lightScheme =
      ColorScheme.fromSeed(
        seedColor: light.brandPrimary,
        brightness: Brightness.light,
      ).copyWith(
        primary: light.brandPrimary,
        onPrimary: light.onBrand,
        primaryContainer: const Color(0xFFDCE9FF),
        onPrimaryContainer: const Color(0xFF002A6B),
        secondary: light.brandSecondary,
        onSecondary: const Color(0xFF001A4D),
        secondaryContainer: const Color(0xFFD6ECFF),
        onSecondaryContainer: const Color(0xFF002B5C),
        tertiary: light.brandTertiary,
        onTertiary: light.onBrand,
        tertiaryContainer: const Color(0xFFDEE6FF),
        onTertiaryContainer: const Color(0xFF00164D),
        error: light.danger,
        onError: light.onBrand,
        errorContainer: const Color(0xFFFFE4E4),
        onErrorContainer: const Color(0xFF6B0F0F),
        surface: light.surface,
        onSurface: light.textPrimary,
        onSurfaceVariant: light.textSecondary,
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFFAFCFF),
        surfaceContainer: light.surfaceMuted,
        surfaceContainerHigh: const Color(0xFFE1EAF7),
        surfaceContainerHighest: const Color(0xFFD9E4F4),
        outline: light.borderStrong,
        outlineVariant: light.border,
        shadow: const Color(0xFF000000),
        scrim: light.scrim,
        inverseSurface: const Color(0xFF0B1B3A),
        onInverseSurface: const Color(0xFFF2F6FF),
        inversePrimary: const Color(0xFF8AB8FF),
        surfaceTint: light.brandPrimary,
        surfaceDim: const Color(0xFFDCE6F5),
        surfaceBright: const Color(0xFFFFFFFF),
      );

  static final ColorScheme darkScheme =
      ColorScheme.fromSeed(
        seedColor: dark.brandPrimary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: dark.brandPrimary,
        onPrimary: const Color(0xFF00214F),
        primaryContainer: const Color(0xFF25272C),
        onPrimaryContainer: const Color(0xFF9CC8FF),
        secondary: dark.brandSecondary,
        onSecondary: const Color(0xFF002B4D),
        secondaryContainer: const Color(0xFF24272B),
        onSecondaryContainer: const Color(0xFF8BD1FF),
        tertiary: dark.brandTertiary,
        onTertiary: const Color(0xFF00286A),
        tertiaryContainer: const Color(0xFF2B2B31),
        onTertiaryContainer: const Color(0xFFB8CEFF),
        error: dark.danger,
        onError: const Color(0xFF4D0000),
        errorContainer: const Color(0xFF7A1414),
        onErrorContainer: const Color(0xFFFFDAD6),
        surface: dark.surface,
        onSurface: dark.textPrimary,
        onSurfaceVariant: dark.textSecondary,
        surfaceContainerLowest: const Color(0xFF0A0A0C),
        surfaceContainerLow: const Color(0xFF141416),
        surfaceContainer: const Color(0xFF1E1E22),
        surfaceContainerHigh: const Color(0xFF2A2A2F),
        surfaceContainerHighest: const Color(0xFF34343A),
        outline: dark.borderStrong,
        outlineVariant: dark.border,
        shadow: const Color(0xFF000000),
        scrim: dark.scrim,
        inverseSurface: const Color(0xFFF2F2F4),
        onInverseSurface: const Color(0xFF17171A),
        inversePrimary: const Color(0xFF0661F9),
        surfaceTint: AppColors.transparent,
        surfaceDim: dark.background,
        surfaceBright: const Color(0xFF2A2A2F),
      );

  /// Current theme's tokens (installed by [AppTheme] via `extensions`).
  static AppColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  AppColors copyWith({
    Brightness? brightness,
    Color? brandPrimary,
    Color? brandSecondary,
    Color? brandTertiary,
    Color? onBrand,
    Color? onBrandMuted,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceMutedSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? border,
    Color? borderSubtle,
    Color? borderStrong,
    Color? borderFocused,
    Color? divider,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? rating,
    Color? primarySoft,
    Color? secondarySoft,
    Color? tertiarySoft,
    Color? successSoft,
    Color? warningSoft,
    Color? dangerSoft,
    Color? infoSoft,
    Color? ratingSoft,
    Color? secondaryGlow,
    Color? tertiaryMuted,
    Color? shadow,
    Color? scrim,
    Color? imageScrim,
  }) {
    return AppColors(
      brightness: brightness ?? this.brightness,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandTertiary: brandTertiary ?? this.brandTertiary,
      onBrand: onBrand ?? this.onBrand,
      onBrandMuted: onBrandMuted ?? this.onBrandMuted,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceMutedSubtle: surfaceMutedSubtle ?? this.surfaceMutedSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      borderFocused: borderFocused ?? this.borderFocused,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      rating: rating ?? this.rating,
      primarySoft: primarySoft ?? this.primarySoft,
      secondarySoft: secondarySoft ?? this.secondarySoft,
      tertiarySoft: tertiarySoft ?? this.tertiarySoft,
      successSoft: successSoft ?? this.successSoft,
      warningSoft: warningSoft ?? this.warningSoft,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      infoSoft: infoSoft ?? this.infoSoft,
      ratingSoft: ratingSoft ?? this.ratingSoft,
      secondaryGlow: secondaryGlow ?? this.secondaryGlow,
      tertiaryMuted: tertiaryMuted ?? this.tertiaryMuted,
      shadow: shadow ?? this.shadow,
      scrim: scrim ?? this.scrim,
      imageScrim: imageScrim ?? this.imageScrim,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      brandPrimary: mix(brandPrimary, other.brandPrimary),
      brandSecondary: mix(brandSecondary, other.brandSecondary),
      brandTertiary: mix(brandTertiary, other.brandTertiary),
      onBrand: mix(onBrand, other.onBrand),
      onBrandMuted: mix(onBrandMuted, other.onBrandMuted),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      surfaceMutedSubtle: mix(surfaceMutedSubtle, other.surfaceMutedSubtle),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textDisabled: mix(textDisabled, other.textDisabled),
      border: mix(border, other.border),
      borderSubtle: mix(borderSubtle, other.borderSubtle),
      borderStrong: mix(borderStrong, other.borderStrong),
      borderFocused: mix(borderFocused, other.borderFocused),
      divider: mix(divider, other.divider),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      danger: mix(danger, other.danger),
      info: mix(info, other.info),
      rating: mix(rating, other.rating),
      primarySoft: mix(primarySoft, other.primarySoft),
      secondarySoft: mix(secondarySoft, other.secondarySoft),
      tertiarySoft: mix(tertiarySoft, other.tertiarySoft),
      successSoft: mix(successSoft, other.successSoft),
      warningSoft: mix(warningSoft, other.warningSoft),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      infoSoft: mix(infoSoft, other.infoSoft),
      ratingSoft: mix(ratingSoft, other.ratingSoft),
      secondaryGlow: mix(secondaryGlow, other.secondaryGlow),
      tertiaryMuted: mix(tertiaryMuted, other.tertiaryMuted),
      shadow: mix(shadow, other.shadow),
      scrim: mix(scrim, other.scrim),
      imageScrim: mix(imageScrim, other.imageScrim),
    );
  }
}
