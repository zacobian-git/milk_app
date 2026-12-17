import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const Color _brand = Color(0xFF176B63);

  static const Color _lightCanvas = Color(0xFFF5F6F5);
  static const Color _lightCard = Colors.white;
  static const Color _lightBorder = Color(0xFFE3E6E4);

  static const Color _darkCanvas = Color(0xFF0F1211);
  static const Color _darkCard = Color(0xFF181C1B);
  static const Color _darkBorder = Color(0xFF262C2A);

  /// Corner radii, kept small and consistent across the app.
  static const double radiusSmall = 8;
  static const double radius = 12;
  static const double radiusLarge = 16;

  /// Status colours used for calendar cells, pills and legends.
  static const Color customLight = Color(0xFFB45F06);
  static const Color customDark = Color(0xFFF0B072);

  static Color customColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? customDark
      : customLight;

  /// Money in the person's favour, such as an advance.
  static Color positiveColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF7FD8A6)
      : const Color(0xFF1E7A4A);

  /// Colour for an amount: owed is red, advance is green, zero is neutral.
  static Color balanceColor(BuildContext context, int balancePaise) {
    if (balancePaise > 0) {
      return Theme.of(context).colorScheme.error;
    }
    if (balancePaise < 0) {
      return positiveColor(context);
    }
    return Theme.of(context).colorScheme.onSurface;
  }

  static final ThemeData light = _build(
    ColorScheme.fromSeed(seedColor: _brand, surface: _lightCanvas),
    canvas: _lightCanvas,
    card: _lightCard,
    border: _lightBorder,
  );

  static final ThemeData dark = _build(
    ColorScheme.fromSeed(
      seedColor: _brand,
      brightness: Brightness.dark,
      surface: _darkCanvas,
    ),
    canvas: _darkCanvas,
    card: _darkCard,
    border: _darkBorder,
  );

  static TextTheme _withTabularFigures(TextTheme theme) {
    const tabular = [FontFeature.tabularFigures()];
    TextStyle? apply(TextStyle? style) =>
        style?.copyWith(fontFeatures: tabular);
    return theme.copyWith(
      displayLarge: apply(theme.displayLarge),
      displayMedium: apply(theme.displayMedium),
      displaySmall: apply(theme.displaySmall),
      headlineLarge: apply(theme.headlineLarge),
      headlineMedium: apply(theme.headlineMedium),
      headlineSmall: apply(theme.headlineSmall),
      titleLarge: apply(theme.titleLarge),
      titleMedium: apply(theme.titleMedium),
      titleSmall: apply(theme.titleSmall),
      bodyLarge: apply(theme.bodyLarge),
      bodyMedium: apply(theme.bodyMedium),
      bodySmall: apply(theme.bodySmall),
      labelLarge: apply(theme.labelLarge),
      labelMedium: apply(theme.labelMedium),
      labelSmall: apply(theme.labelSmall),
    );
  }

  static ThemeData _build(
    ColorScheme colors, {
    required Color canvas,
    required Color card,
    required Color border,
  }) {
    final rounded = BorderRadius.circular(radius);
    final roundedSmall = BorderRadius.circular(radiusSmall);
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors.copyWith(outlineVariant: border),
      scaffoldBackgroundColor: canvas,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
    );
    final text = _withTabularFigures(base.textTheme);
    // A button's textStyle replaces the default label style rather than
    // merging with it, so start from labelLarge to keep its font and size.
    final buttonText = text.labelLarge?.copyWith(fontWeight: FontWeight.w600);

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: text.titleLarge?.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: rounded,
          side: BorderSide(color: border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: roundedSmall),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: roundedSmall),
          side: BorderSide(color: border),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: roundedSmall),
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: roundedSmall),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: roundedSmall),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: roundedSmall,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: roundedSmall,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: roundedSmall,
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: roundedSmall,
          borderSide: BorderSide(color: colors.error),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: roundedSmall),
        side: BorderSide(color: border),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: colors.secondaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: roundedSmall),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: roundedSmall),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radiusLarge),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: roundedSmall),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 1,
        highlightElevation: 2,
        shape: RoundedRectangleBorder(borderRadius: rounded),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: roundedSmall),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
    );
  }
}
