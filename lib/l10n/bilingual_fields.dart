import 'package:flutter/material.dart';

import 'app_localizations.dart';

/// When UI is English, prefer Firestore fields ending with `_en`.
/// If missing or empty, or locale is Arabic, use the default field names.

bool _preferEnglish(Locale locale) => locale.languageCode == 'en';

String? _trimNonEmpty(Map<String, dynamic> data, String key) {
  final v = (data[key] as String?)?.trim();
  return (v != null && v.isNotEmpty) ? v : null;
}

String localizedChildName(
  Locale locale,
  Map<String, dynamic> data,
  String fallback,
) {
  if (_preferEnglish(locale)) {
    for (final k in ['child_name_en', 'name_en', 'display_name_en']) {
      final v = _trimNonEmpty(data, k);
      if (v != null) return v;
    }
  }
  for (final k in ['child_name', 'name', 'display_name']) {
    final v = _trimNonEmpty(data, k);
    if (v != null) return v;
  }
  return fallback;
}

/// Short label for lists/cards: [child_first_name_ar] / [child_first_name_en] by UI language.
/// If those are missing, falls back to [localizedChildName].
String localizedChildFirstName(
  Locale locale,
  Map<String, dynamic> data,
  String fallback,
) {
  if (_preferEnglish(locale)) {
    final en = _trimNonEmpty(data, 'child_first_name_en');
    if (en != null) return en;
    final ar = _trimNonEmpty(data, 'child_first_name_ar');
    if (ar != null) return ar;
  } else {
    final ar = _trimNonEmpty(data, 'child_first_name_ar');
    if (ar != null) return ar;
    final en = _trimNonEmpty(data, 'child_first_name_en');
    if (en != null) return en;
  }
  return localizedChildName(locale, data, fallback);
}

String localizedUserDisplayName(
  Locale locale,
  Map<String, dynamic> data,
  String fallback,
) {
  if (_preferEnglish(locale)) {
    for (final k in ['display_name_en', 'name_en']) {
      final v = _trimNonEmpty(data, k);
      if (v != null) return v;
    }
  }
  for (final k in ['display_name', 'name']) {
    final v = _trimNonEmpty(data, k);
    if (v != null) return v;
  }
  return fallback;
}

/// Title: English UI uses [vaccine_name_en] when non-empty, else [vaccine_name].
/// Arabic UI uses [vaccine_name] only.
String localizedVaccineName(
  Locale locale,
  Map<String, dynamic> vaccineDoc,
  String docIdFallback,
) {
  if (_preferEnglish(locale)) {
    final en = _trimNonEmpty(vaccineDoc, 'vaccine_name_en');
    if (en != null) return en;
    final fallback = _trimNonEmpty(vaccineDoc, 'vaccine_name');
    if (fallback != null) return fallback;
    return docIdFallback;
  }
  final base = _trimNonEmpty(vaccineDoc, 'vaccine_name');
  if (base != null) return base;
  return docIdFallback;
}

/// Description: English UI uses [description_en] when non-empty, else [description].
/// Arabic UI uses [description] only.
String? localizedVaccineDescription(
  Locale locale,
  Map<String, dynamic> vaccineDoc,
) {
  if (_preferEnglish(locale)) {
    final en = _trimNonEmpty(vaccineDoc, 'description_en');
    if (en != null) return en;
    return _trimNonEmpty(vaccineDoc, 'description');
  }
  return _trimNonEmpty(vaccineDoc, 'description');
}

/// Prefer `blood_type_en` in English UI when present.
String localizedBloodType(Locale locale, Map<String, dynamic> data) {
  if (_preferEnglish(locale)) {
    final v = _trimNonEmpty(data, 'blood_type_en');
    if (v != null) return v;
  }
  return _trimNonEmpty(data, 'blood_type') ?? '';
}

/// Maps stored gender values (Arabic/English) to localized labels.
String localizedGenderLabel(AppLocalizations l10n, String? raw) {
  final s = (raw ?? '').trim();
  if (s.isEmpty) return '';
  final g = s.toLowerCase();
  if (s == 'ذكر' || g == 'male' || g == 'm') return l10n.genderMale;
  if (s == 'انثى' || s == 'أنثى' || g == 'female' || g == 'f') {
    return l10n.genderFemale;
  }
  return s;
}

bool isMaleGender(String? raw) {
  final s = (raw ?? '').trim();
  final g = s.toLowerCase();
  return s == 'ذكر' || g == 'male' || g == 'm';
}

bool isFemaleGender(String? raw) {
  final s = (raw ?? '').trim();
  final g = s.toLowerCase();
  return s == 'انثى' || s == 'أنثى' || g == 'female' || g == 'f';
}
