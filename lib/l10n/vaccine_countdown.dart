import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';
import '../theme/brand_colors.dart';

/// Orange highlight when the scheduled dose is due within 7 calendar days (inclusive).
const Color kVaccineCountdownUrgentOrange = Color(0xFFFF9800);

DateTime vaccineDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Calendar distance from [from] to [to] (date-only), with [from] <= [to].
({int years, int months, int days}) vaccineCalendarDifferencePositive(
  DateTime from,
  DateTime to,
) {
  final fromD = vaccineDateOnly(from);
  final toD = vaccineDateOnly(to);
  assert(!toD.isBefore(fromD));

  var y = toD.year - fromD.year;
  var m = toD.month - fromD.month;
  var d = toD.day - fromD.day;
  if (d < 0) {
    m--;
    final prevMonthLast = DateTime(toD.year, toD.month, 0);
    d += prevMonthLast.day;
  }
  if (m < 0) {
    y--;
    m += 12;
  }
  return (years: y, months: m, days: d);
}

Color vaccineCountdownUrgencyColor({
  required DateTime exactDate,
  required DateTime now,
  required bool isTaken,
}) {
  if (isTaken) return kSecondaryText;
  final e = vaccineDateOnly(exactDate);
  final n = vaccineDateOnly(now);
  if (e.isBefore(n)) return kError;
  final daysUntil = e.difference(n).inDays;
  if (daysUntil >= 0 && daysUntil <= 7) return kVaccineCountdownUrgentOrange;
  return kSecondaryText;
}

String _unitYear(AppLocalizations l, int y) {
  if (y <= 0) return '';
  if (y == 1) return l.vaccineUnitYearOne;
  return l.vaccineUnitYears(y);
}

String _unitMonth(AppLocalizations l, int m) {
  if (m <= 0) return '';
  if (m == 1) return l.vaccineUnitMonthOne;
  return l.vaccineUnitMonths(m);
}

String _unitDay(AppLocalizations l, int d) {
  if (d <= 0) return '';
  if (d == 1) return l.vaccineUnitDayOne;
  return l.vaccineUnitDays(d);
}

String _joinYmd(BuildContext context, List<String> parts) {
  if (parts.isEmpty) return '';
  final sep = Localizations.localeOf(context).languageCode == 'ar' ? '، ' : ', ';
  return parts.join(sep);
}

String vaccineScheduleDateLine(BuildContext context, DateTime exactDate) {
  final l10n = AppLocalizations.of(context)!;
  final loc = Localizations.localeOf(context).toString();
  final formatted = DateFormat('dd/MM/yyyy', loc).format(vaccineDateOnly(exactDate));
  return '${l10n.vaccineScheduleDatePrefix}$formatted';
}

/// Countdown from today to [exactDate], or elapsed time if overdue. [isTaken] shows a neutral completed line.
String vaccineCountdownText(
  BuildContext context,
  DateTime exactDate, {
  required bool isTaken,
}) {
  final l10n = AppLocalizations.of(context)!;
  if (isTaken) return l10n.vaccineCountdownCompleted;

  final now = vaccineDateOnly(DateTime.now());
  final exact = vaccineDateOnly(exactDate);

  if (exact == now) {
    return '${l10n.vaccineCountdownPrefix}${l10n.vaccineCountdownDueToday}';
  }

  if (exact.isAfter(now)) {
    final diff = vaccineCalendarDifferencePositive(now, exact);
    final parts = <String>[
      _unitYear(l10n, diff.years),
      _unitMonth(l10n, diff.months),
      _unitDay(l10n, diff.days),
    ].where((s) => s.isNotEmpty).toList();
    final body = parts.isEmpty ? l10n.vaccineCountdownDueToday : _joinYmd(context, parts);
    return '${l10n.vaccineCountdownPrefix}$body';
  }

  final diff = vaccineCalendarDifferencePositive(exact, now);
  final parts = <String>[
    _unitYear(l10n, diff.years),
    _unitMonth(l10n, diff.months),
    _unitDay(l10n, diff.days),
  ].where((s) => s.isNotEmpty).toList();
  final body = parts.isEmpty ? l10n.vaccineCountdownDueToday : _joinYmd(context, parts);
  return '${l10n.vaccineCountdownOverduePrefix}$body';
}
