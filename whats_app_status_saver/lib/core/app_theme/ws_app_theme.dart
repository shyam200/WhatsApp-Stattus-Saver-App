import 'package:flutter/material.dart';

import '../../resources/ws_colors.dart';

/// Light and dark themes for the app. Which one is shown is decided by the
/// user's theme mode (System / Light / Dark), see [ThemePreference].
class WSAppTheme {
  static ThemeData light() => _build(isDark: false);
  static ThemeData dark() => _build(isDark: true);

  static ThemeData _build({required bool isDark}) {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final swatch =
        isDark ? WSColors.whiteMaterialColor : WSColors.lightGreenMaterialColor;

    return ThemeData(
      brightness: brightness,
      primaryColor: isDark ? Colors.white : Colors.black,
      disabledColor: Colors.grey,
      canvasColor: isDark ? Colors.grey[900] : Colors.grey[300],
      colorScheme:
          ColorScheme.fromSwatch(primarySwatch: swatch, brightness: brightness),
      textTheme: TextTheme(
        displayMedium: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.blueGrey[800],
            fontFamily: 'PlayfairDisplay',
            fontWeight: FontWeight.bold),
        bodySmall: TextStyle(
            color: isDark ? Colors.grey[200] : Colors.blueGrey[800],
            fontSize: 16,
            fontFamily: 'Montserrat'),
        bodyMedium: TextStyle(
            color: isDark ? Colors.grey[200] : Colors.blueGrey[800],
            fontSize: 18,
            fontFamily: 'Montserrat'),
        bodyLarge: TextStyle(
            color: isDark ? Colors.grey[300] : Colors.blueGrey[600],
            fontSize: 20,
            fontFamily: 'Montserrat'),
        // Button labels
        labelLarge: TextStyle(
            color: isDark ? Colors.grey[200] : Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Montserrat'),
      ),
      iconTheme: IconThemeData(color: isDark ? Colors.grey[800] : Colors.white),
      // Used by the positive button in WSCommonDialog.
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          textStyle:
              const WidgetStatePropertyAll(TextStyle(color: Colors.white)),
          backgroundColor: WidgetStatePropertyAll(isDark
              ? Colors.blueGrey[400]
              : WSColors.lightGreenMaterialColor.shade600),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0.0,
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: isDark ? Colors.grey[800] : WSColors.darkGreenColor,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? Colors.white : WSColors.lightGreenMaterialColor,
      ),
    );
  }
}
