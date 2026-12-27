import 'package:material_ui/material_ui.dart';

const atlasInk = Color(0xff23372d);
const atlasPaper = Color(0xfff7f1e4);
const atlasCopper = Color(0xff974426);

ThemeData assistantTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: atlasCopper,
        brightness: brightness,
        surface: dark ? const Color(0xff201d17) : atlasPaper,
      ).copyWith(
        primary: dark ? const Color(0xfff4aa83) : const Color(0xff8f3a20),
        onPrimary: dark ? const Color(0xff331306) : const Color(0xfffff6e8),
        primaryContainer: dark
            ? const Color(0xff60321f)
            : const Color(0xfff3d4bd),
        onPrimaryContainer: dark
            ? const Color(0xffffdccb)
            : const Color(0xff492413),
        secondaryContainer: dark
            ? const Color(0xff334638)
            : const Color(0xffdfe8d8),
        onSecondaryContainer: dark ? const Color(0xffe2eedc) : atlasInk,
        outlineVariant: dark
            ? const Color(0xff5c5042)
            : const Color(0xffd2c3ab),
        surfaceContainerLowest: dark
            ? const Color(0xff181611)
            : const Color(0xfffffcf4),
        surfaceContainerLow: dark
            ? const Color(0xff29251d)
            : const Color(0xffeee4d3),
      );

  final theme = ThemeData(useMaterial3: true, colorScheme: colors);
  const corners = BorderRadius.all(Radius.circular(4));
  final type = theme.textTheme;
  return theme.copyWith(
    scaffoldBackgroundColor: colors.surface,
    textTheme: type.copyWith(
      headlineLarge: atlasHeading(type.headlineLarge, size: 48),
      headlineMedium: atlasHeading(type.headlineMedium, size: 34),
      titleLarge: atlasHeading(type.titleLarge, size: 25),
      titleMedium: type.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: type.bodyLarge?.copyWith(height: 1.55),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
      border: const OutlineInputBorder(borderRadius: corners),
      enabledBorder: OutlineInputBorder(
        borderRadius: corners,
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: corners,
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: colors.surface,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: const RoundedRectangleBorder(borderRadius: corners),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: colors.outlineVariant),
        shape: const RoundedRectangleBorder(borderRadius: corners),
      ),
    ),
    chipTheme: theme.chipTheme.copyWith(
      shape: const RoundedRectangleBorder(borderRadius: corners),
      side: BorderSide(color: colors.outlineVariant),
    ),
  );
}

TextStyle? atlasHeading(TextStyle? base, {required double size}) =>
    base?.copyWith(
      fontFamily: 'Atlas Serif',
      fontFamilyFallback: const ['Noto Serif', 'serif'],
      fontSize: size,
      height: 1.15,
      letterSpacing: -0.65,
      fontWeight: FontWeight.w700,
    );

class AssistantMark extends StatelessWidget {
  const AssistantMark({super.key, this.size = 42, this.onDark = false});
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: onDark ? atlasPaper : colors.primary,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(14),
            bottomLeft: Radius.circular(14),
          ),
        ),
        child: Icon(
          Icons.explore_outlined,
          size: size * .57,
          color: onDark ? atlasInk : colors.onPrimary,
        ),
      ),
    );
  }
}
