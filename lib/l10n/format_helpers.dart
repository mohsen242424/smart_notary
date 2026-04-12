import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';

String formatMediumDate(BuildContext context, DateTime? date) {
  final l10n = AppLocalizations.of(context)!;
  if (date == null) return l10n.dateNone;
  final loc = Localizations.localeOf(context).toString();
  return DateFormat.yMMMMd(loc).format(date);
}

String formatDayCountPhrase(BuildContext context, int n) {
  final l10n = AppLocalizations.of(context)!;
  final lang = Localizations.localeOf(context).languageCode;
  if (lang == 'ar') {
    if (n == 1) return l10n.homeOneDay;
    if (n == 2) return 'يومين';
    if (n >= 3 && n <= 10) return '$n أيام';
    return '$n يوماً';
  }
  if (n == 1) return '1 day';
  return '$n days';
}

String homeReminderMessage(
  BuildContext context, {
  required DateTime? bestDate,
  required String childName,
}) {
  final l10n = AppLocalizations.of(context)!;
  final now = DateTime.now();
  if (bestDate == null) return l10n.homeNoUpcomingVaccine;
  final rawDays = bestDate.difference(now).inHours / 24;
  final days = rawDays.ceil();
  final name = childName;
  if (days > 0) {
    final daysText = formatDayCountPhrase(context, days);
    return l10n.homeReminderDaysLeft(daysText, name);
  }
  if (days == 0) {
    return l10n.homeReminderToday(name);
  }
  final lateDays = days.abs();
  final lateText = formatDayCountPhrase(context, lateDays);
  return l10n.homeReminderOverdue(name, lateText);
}

String formatChildAge(BuildContext context, DateTime? bd) {
  final l10n = AppLocalizations.of(context)!;
  if (bd == null) return l10n.ageUnknown;
  final lang = Localizations.localeOf(context).languageCode;
  final now = DateTime.now();
  var years = now.year - bd.year;
  var months = now.month - bd.month;
  if (now.day < bd.day) months -= 1;
  if (months < 0) {
    years -= 1;
    months += 12;
  }

  if (lang == 'ar') {
    if (years <= 0) {
      if (months < 1) return l10n.ageUnderOneMonth;
      if (months == 1) return l10n.ageOneMonth;
      return '$months ${months <= 10 ? 'أشهر' : 'شهراً'}';
    }
    if (months == 0) {
      return years == 1 ? l10n.ageOneYear : '$years ${years <= 10 ? 'سنوات' : 'سنة'}';
    }
    final yText = years == 1 ? 'سنة' : '$years سنوات';
    final mText = months == 1 ? 'شهر' : '$months أشهر';
    return '$yText و $mText';
  }

  if (years <= 0) {
    if (months < 1) return l10n.ageUnderOneMonth;
    if (months == 1) return l10n.ageOneMonth;
    return '$months months';
  }
  if (months == 0) {
    return years == 1 ? l10n.ageOneYear : '$years years';
  }
  final yPart = years == 1 ? '1 year' : '$years years';
  final mPart = months == 1 ? '1 month' : '$months months';
  return '$yPart and $mPart';
}

String localizedAppointmentStatus(AppLocalizations l10n, String raw) {
  switch (raw.toLowerCase().trim()) {
    case 'completed':
    case 'done':
      return l10n.apptStatusCompleted;
    case 'cancelled':
    case 'canceled':
      return l10n.apptStatusCancelled;
    case 'overdue':
      return l10n.apptStatusOverdue;
    case 'postponed':
      return l10n.apptStatusPostponed;
    case 'scheduled':
      return l10n.apptStatusScheduled;
    case 'missed':
      return l10n.apptStatusMissed;
    case 'upcoming':
    default:
      return l10n.apptStatusUpcoming;
  }
}

String localizedVaccinationHistoryStatus(AppLocalizations l10n, String? raw) {
  final s = raw?.toLowerCase().trim() ?? '';
  if (s.isEmpty) return l10n.commonCompleted;
  if (s == 'taken' || s == 'completed') return l10n.commonCompleted;
  return (raw ?? '').trim();
}
