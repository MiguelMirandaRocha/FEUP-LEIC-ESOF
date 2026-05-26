import 'package:flutter/material.dart';

// ── Paleta de marca (esmeralda / menta / âmbar) ─────────────────────────────
/// Verde esmeralda médio — primária (frescura, segurança).
const Color _kEmerald = Color(0xFF10B981);
/// Verde menta claro — fundos de categorias, chips, cartões suaves.
const Color _kMint = Color(0xFFD1FAE5);
/// Âmbar — destaque: preços, CTAs secundários, acentos.
const Color _kAmber = Color(0xFFF59E0B);
/// Azul bem clarinho — fundo base do ecrã (scaffold / surface).
const Color _kSurfaceBlue = Color(0xFFEFF6FF);
/// Texto principal (slate moderno).
const Color _kSlate = Color(0xFF0F172A);

/// Cantos partilhados — UI mais polida e menos “quadrada”.
abstract final class AppRadii {
  static const double xs = 10;
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 22;
  static const double xl = 28;
  static const double navPill = 28;
}

/// Central motion constants (widgets should respect [MediaQuery.disableAnimationsOf]).
abstract final class AppMotion {
  static const Duration tabSwitch = Duration(milliseconds: 250);
  static const Duration listReveal = Duration(milliseconds: 220);
}

/// Semantic colors not covered por papéis típicos do [ColorScheme] (SnackBars).
@immutable
class AppSemantics extends ThemeExtension<AppSemantics> {
  const AppSemantics({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  static AppSemantics of(BuildContext context) {
    final ext = Theme.of(context).extension<AppSemantics>();
    assert(ext != null, 'ThemeData.extensions must include AppSemantics');
    return ext!;
  }

  @override
  AppSemantics copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
  }) {
    return AppSemantics(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
    );
  }

  @override
  AppSemantics lerp(ThemeExtension<AppSemantics>? other, double t) {
    if (other is! AppSemantics) return this;
    return AppSemantics(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
    );
  }
}

ShapeBorder _roundedShape(double r) =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

ThemeData buildLightTheme() {
  final base = ColorScheme.fromSeed(
    seedColor: _kEmerald,
    brightness: Brightness.light,
    dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
  );

  final colorScheme = base.copyWith(
    primary: _kEmerald,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFA7F3D0),
    onPrimaryContainer: const Color(0xFF064E3B),
    // Menta clara como secundária de superfície / categorias.
    secondary: _kMint,
    onSecondary: _kSlate,
    secondaryContainer: _kMint,
    onSecondaryContainer: const Color(0xFF065F46),
    // Âmbar como destaque terciário (preços, acentos).
    tertiary: _kAmber,
    onTertiary: _kSlate,
    tertiaryContainer: const Color(0xFFFEF3C7),
    onTertiaryContainer: const Color(0xFF92400E),
    surface: _kSurfaceBlue,
    onSurface: _kSlate,
    onSurfaceVariant: const Color(0xFF64748B),
    surfaceContainerLowest: const Color(0xFFFAFCFF),
    surfaceContainerLow: const Color(0xFFE8F1FB),
    surfaceContainer: const Color(0xFFDDEAF8),
    surfaceContainerHigh: const Color(0xFFD2E3F5),
    surfaceContainerHighest: const Color(0xFFC7DCF2),
    outline: _kSlate.withValues(alpha: 0.14),
    outlineVariant: _kSlate.withValues(alpha: 0.09),
    shadow: _kSlate.withValues(alpha: 0.12),
    scrim: _kSlate.withValues(alpha: 0.45),
  );

  const semantics = AppSemantics(
    success: Color(0xFF059669),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFFFFFFFF),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    extensions: const [semantics],
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: colorScheme.shadow,
      surfaceTintColor: colorScheme.primary.withValues(alpha: 0.06),
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      iconTheme: IconThemeData(color: colorScheme.onSurface),
    ),
    cardTheme: CardThemeData(
      elevation: 0.5,
      surfaceTintColor: colorScheme.primary.withValues(alpha: 0.04),
      shadowColor: colorScheme.shadow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
    ),
    dialogTheme: DialogThemeData(
      elevation: 2,
      surfaceTintColor: colorScheme.primary.withValues(alpha: 0.05),
      shape: _roundedShape(AppRadii.xl),
      backgroundColor: colorScheme.surfaceContainerLow,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      elevation: 2,
      surfaceTintColor: colorScheme.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      backgroundColor: colorScheme.surfaceContainerLow,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
        elevation: 0,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
        side: BorderSide(color: colorScheme.outline),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.sm)),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      dividerHeight: 0,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return colorScheme.primary.withValues(alpha: 0.08);
        }
        return colorScheme.primary.withValues(alpha: 0.04);
      }),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 2,
      highlightElevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
    ),
  );
}
