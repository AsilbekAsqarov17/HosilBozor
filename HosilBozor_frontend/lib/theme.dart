import 'package:material_ui/material_ui.dart';

/// Colors and type from docs/design/design-system.md.
abstract final class Hosil {
  static const green = Color(0xFF2E7D32);
  static const ink = Color(0xFF16211B);
  static const quiet = Color(0xFF55645B);
  static const leafWash = Color(0xFFEEF4EF);
  static const selectedWash = Color(0xFFE4F0E7);
  static const line = Color(0xFFE3E9E4);
  static const fieldBorder = Color(0xFF87958C);
  static const apricot = Color(0xFFF2A03D);
  static const red = Color(0xFFA8351F);

  static const title = TextStyle(fontSize: 27, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -0.5);
  static const price = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
  static const itemTitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0);
  static const label = TextStyle(fontWeight: FontWeight.w600);
  static const small = TextStyle(fontSize: 13, color: quiet, letterSpacing: 0);
  static const error = TextStyle(color: red, fontWeight: FontWeight.w600);
}

ThemeData hosilTheme() {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const buttonText = TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w600);
  const buttonSize = Size(48, 52);
  WidgetStateProperty<BorderSide?> outline([BorderSide? normal]) => WidgetStateProperty.resolveWith((states) =>
      states.contains(WidgetState.focused) ? const BorderSide(color: Hosil.apricot, width: 3) : normal);
  OutlineInputBorder field(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color, width: width));

  return ThemeData(
    fontFamily: 'Inter',
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: Hosil.green).copyWith(
      primary: Hosil.green,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: Hosil.ink,
      onSurfaceVariant: Hosil.quiet,
      error: Hosil.red,
      outline: Hosil.fieldBorder,
      outlineVariant: Hosil.line,
      secondaryContainer: Hosil.selectedWash,
      onSecondaryContainer: Hosil.ink,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 15, height: 1.4, letterSpacing: 0),
      bodyMedium: TextStyle(fontSize: 15, height: 1.4, letterSpacing: 0),
      labelMedium: TextStyle(fontSize: 13, letterSpacing: 0),
    ).apply(bodyColor: Hosil.ink, displayColor: Hosil.ink),
    dividerTheme: const DividerThemeData(color: Hosil.line, space: 1, thickness: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Hosil.ink,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(fontFamily: 'Inter', fontSize: 17, fontWeight: FontWeight.w600, color: Hosil.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, shape: shape, textStyle: buttonText)
          .copyWith(side: outline()),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: buttonSize, shape: shape, textStyle: buttonText)
          .copyWith(side: outline(const BorderSide(color: Hosil.fieldBorder))),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: buttonText.copyWith(fontSize: 15)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: field(Hosil.fieldBorder),
      focusedBorder: field(Hosil.green, 2),
      errorBorder: field(Hosil.red),
      focusedErrorBorder: field(Hosil.red, 2),
      disabledBorder: field(Hosil.line),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Hosil.selectedWash,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Hosil.ink,
      contentTextStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, color: Colors.white),
    ),
  );
}
