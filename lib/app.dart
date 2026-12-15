import 'package:flutter/material.dart';

import 'l10n/app_strings.dart';
import 'screens/home_screen.dart';
import 'services/preferences_service.dart';

class App extends StatelessWidget {
  const App({super.key, required this.preferences});

  final PreferencesService preferences;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(preferences.uiLanguage == 'zh');
    final locale = preferences.uiLanguage == 'zh'
        ? const Locale('zh', 'CN')
        : const Locale('en', 'US');

    return MaterialApp(
      title: strings.appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C5CE7),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        fontFamily: 'Noto Sans SC',
        textTheme: Typography.whiteMountainView.copyWith(
          headlineLarge: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF8FAFC),
          ),
          titleLarge: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF8FAFC),
          ),
          bodyMedium: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: Color(0xFFCBD5E1),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0x141B2E4A),
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0x0FFFFFFF),
          labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
          hintStyle: const TextStyle(color: Color(0xFF64748B)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF22D3EE), width: 1.5),
          ),
        ),
        sliderTheme: SliderThemeData(
          activeTrackColor: const Color(0xFF6C5CE7),
          inactiveTrackColor: const Color(0xFF334155),
          thumbColor: const Color(0xFF22D3EE),
          overlayColor: const Color(0x2222D3EE),
          valueIndicatorColor: const Color(0xFF6C5CE7),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1B2446),
          contentTextStyle: const TextStyle(color: Color(0xFFF8FAFC)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: HomeScreen(preferences: preferences),
    );
  }
}
