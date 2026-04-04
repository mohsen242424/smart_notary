import 'package:flutter/material.dart';

import 'brand_colors.dart';

ThemeData buildManaaTheme() {
  const radius = Radius.circular(24);

  final scheme = ColorScheme.fromSeed(
    seedColor: kPrimaryBlue,
    brightness: Brightness.light,
  ).copyWith(
    primary: kPrimaryBlue,
    surface: Colors.white,
    error: kError,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kPrimaryBackground,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        color: kPrimaryText,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: TextStyle(
        color: kPrimaryText,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: kPrimaryText),
      bodyMedium: TextStyle(color: kSecondaryText),
      labelLarge: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPrimaryBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: kPrimaryText),
      titleTextStyle: TextStyle(
        color: kPrimaryText,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(radius),
      ),
      margin: EdgeInsets.zero,
      shadowColor: const Color(0x1A000000),
      surfaceTintColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF5F8FC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: kPrimaryBlue, width: 1),
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      labelStyle: const TextStyle(color: kSecondaryText),
      prefixIconColor: kPrimaryBlue,
      suffixIconColor: kSecondaryText,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kPrimaryBlue,
        side: const BorderSide(color: kPrimaryBlue),
        minimumSize: const Size(double.infinity, 54),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kPrimaryBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 54),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: kPrimaryBlue,
      unselectedItemColor: Color(0xFF7F8791),
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500),
      backgroundColor: Colors.white,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      indicatorColor: kPrimaryBlue.withValues(alpha: 0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected ? kPrimaryBlue : const Color(0xFF7F8791),
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? kPrimaryBlue : const Color(0xFF7F8791),
          size: 24,
        );
      }),
    ),
    listTileTheme: const ListTileThemeData(
      tileColor: Colors.white,
      iconColor: kPrimaryBlue,
      textColor: kPrimaryText,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? kPrimaryBlue : Colors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? kPrimaryBlue.withValues(alpha: 0.45)
            : const Color(0xFFCCCCCC),
      ),
    ),
    dividerColor: const Color(0xFFE7ECF3),
  );
}

