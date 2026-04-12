import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefsLanguageCode = 'app.language_code';

Locale? _localeFromPrefs;

/// Loads persisted locale before [runApp] so the first frame matches user choice.
Future<void> bootstrapAppLocaleFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString(_prefsLanguageCode);
  if (code == null || code.isEmpty) return;
  final normalized = code.toLowerCase().trim();
  if (normalized == 'en' || normalized == 'ar') {
    _localeFromPrefs = Locale(normalized);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>(
  (ref) => LocaleNotifier(_localeFromPrefs ?? const Locale('ar')),
);

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(super.initial);

  Future<void> setLocaleCode(String code) async {
    final normalized = code.toLowerCase().trim();
    if (normalized != 'en' && normalized != 'ar') return;
    state = Locale(normalized);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsLanguageCode, normalized);
  }

  /// `true` = English, `false` = Arabic (matches account screen switch).
  Future<void> updateLanguage(bool useEnglish) =>
      setLocaleCode(useEnglish ? 'en' : 'ar');
}
