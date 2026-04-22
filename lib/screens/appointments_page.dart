import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_service.dart';
import '../models/appointment.dart';
import '../l10n/app_localizations.dart';
import '../l10n/bilingual_fields.dart';
import '../l10n/format_helpers.dart';
import '../providers/selected_child_provider.dart';
import '../services/appointment_auto_seed.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';

DateTime _dateOnlyLocal(DateTime d) => DateTime(d.year, d.month, d.day);

/// Display-only (FlutterFlow schema has no health_center / location_url on `appointments`).
const String kAppointmentDefaultHealthCenterDisplay = 'مركز صحي عمان الشامل';

String get kAppointmentDefaultLocationUrlDisplay =>
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(kAppointmentDefaultHealthCenterDisplay)}';

List<DocumentReference<Map<String, dynamic>>> _extractChildRefs(Map<String, dynamic> profile) {
  final result = <DocumentReference<Map<String, dynamic>>>[];
  final related = profile['related_children'];
  if (related is! List) return result;
  for (final item in related) {
    if (item is DocumentReference<Map<String, dynamic>>) {
      result.add(item);
    } else if (item is DocumentReference) {
      result.add(FirebaseFirestore.instance.doc(item.path));
    } else if (item is String && item.isNotEmpty) {
      result.add(FirebaseFirestore.instance.collection('child').doc(item));
    }
  }
  return result;
}

/// Loads `child` documents for the signed-in parent (`parent_uid` == Firebase Auth UID).
Future<List<DocumentReference<Map<String, dynamic>>>> _fetchChildRefsByParentUid() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return [];
  // ignore: avoid_print
  print(
    'DEBUG: Fetching children for parent UID: ${user.uid} from collection: $kAppointmentChildCollection',
  );
  final snap = await FirebaseFirestore.instance
      .collection(kAppointmentChildCollection)
      .where('parent_uid', isEqualTo: user.uid)
      .get();
  return snap.docs.map((d) => d.reference).toList();
}

/// Profile (optional) + child refs: prefers `child` query by [parent_uid], falls back to `related_children`.
Future<
    ({
      Map<String, dynamic>? profile,
      List<DocumentReference<Map<String, dynamic>>> refs,
    })> _bootstrapAppointmentsPageData() async {
  final profile = await AuthService().getCurrentUserProfile();
  final queryRefs = await _fetchChildRefsByParentUid();
  final refs = queryRefs.isNotEmpty ? queryRefs : _extractChildRefs(profile ?? {});
  return (profile: profile, refs: refs);
}

DateTime? _readBirthDate(Map<String, dynamic>? data) {
  if (data == null) return null;
  for (final key in ['birth_date', 'date_of_birth', 'dob']) {
    final raw = data[key];
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String && raw.trim().isNotEmpty) {
      final p = DateTime.tryParse(raw.trim());
      if (p != null) return p;
    }
  }
  return null;
}

String _appointmentCountdownLine(AppLocalizations l10n, DateTime planned) {
  final today = _dateOnlyLocal(DateTime.now());
  final p = _dateOnlyLocal(planned);
  final diff = p.difference(today).inDays;
  if (diff == 0) return l10n.appointmentsDueToday;
  if (diff > 0) return l10n.appointmentsDueInDays(diff);
  return l10n.appointmentsOverdueDaysAgo(-diff);
}

Color _statusBadgeColor(String status) {
  switch (status.toLowerCase().trim()) {
    case 'completed':
    case 'done':
      return kSuccess;
    case 'cancelled':
    case 'canceled':
      return kError;
    case 'overdue':
    case 'missed':
      return kError;
    case 'postponed':
      return kWarning;
    case 'scheduled':
    case 'upcoming':
    default:
      return kPrimaryBlue;
  }
}

class AppointmentsPage extends ConsumerStatefulWidget {
  const AppointmentsPage({super.key});

  @override
  ConsumerState<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends ConsumerState<AppointmentsPage> {
  late final Future<
      ({
        Map<String, dynamic>? profile,
        List<DocumentReference<Map<String, dynamic>>> refs,
      })> _appointmentsBootstrapFuture;

  String? _lastChildRefsKey;
  bool _seedAttemptedForChild = false;
  String? _seedAttemptedPath;
  bool _seeding = false;

  @override
  void initState() {
    super.initState();
    _appointmentsBootstrapFuture = _bootstrapAppointmentsPageData();
  }

  Future<void> _maybeSeedAppointments(
    DocumentReference<Map<String, dynamic>> childRef,
    int docCount,
  ) async {
    if (docCount > 0 || _seeding) return;
    if (_seedAttemptedPath == childRef.path && _seedAttemptedForChild) return;

    setState(() => _seeding = true);
    try {
      final snap = await childRef.get();
      final birth = _readBirthDate(snap.data());
      if (birth == null) {
        return;
      }
      await ensureAppointmentsSeededForChild(childRef);
    } catch (_) {
      // Firestore rules or network — avoid tight retry loop; user can reopen tab.
    } finally {
      if (mounted) setState(() => _seeding = false);
      _seedAttemptedForChild = true;
      _seedAttemptedPath = childRef.path;
    }
  }

  void _ensureSelectedChildInList(List<DocumentReference<Map<String, dynamic>>> refs) {
    if (refs.isEmpty) return;
    final key = refs.map((r) => r.path).join('|');
    if (_lastChildRefsKey == key) return;
    _lastChildRefsKey = key;
    _seedAttemptedForChild = false;
    _seedAttemptedPath = null;

    final selected = ref.read(selectedChildProvider);
    final valid = selected != null && refs.any((r) => r.path == selected.path);
    if (!valid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(selectedChildProvider.notifier).select(refs.first);
      });
    }
  }

  Future<void> _openBookSheet({
    required List<DocumentReference<Map<String, dynamic>>> childRefs,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _BookAppointmentSheet(
          childRefs: childRefs,
          initialDate: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _addToCalendar({
    required BuildContext context,
    required String vaccineName,
    required DateTime planned,
    required String healthCenter,
    required String childName,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final start = _dateOnlyLocal(planned);
    final end = DateTime(start.year, start.month, start.day, 23, 59);
    final event = Event(
      title: vaccineName,
      description: '$healthCenter\n$childName',
      location: healthCenter,
      startDate: start,
      endDate: end,
      allDay: true,
    );
    try {
      final ok = await Add2Calendar.addEvent2Cal(event);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? l10n.appointmentsCalendarAdded : l10n.appointmentsCalendarError)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.appointmentsCalendarError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final selectedChild = ref.watch(selectedChildProvider);

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      // Custom Hero Header instead of AppBar
      floatingActionButton: FutureBuilder<
          ({
            Map<String, dynamic>? profile,
            List<DocumentReference<Map<String, dynamic>>> refs,
          })>(
        future: _appointmentsBootstrapFuture,
        builder: (context, profileSnap) {
          if (profileSnap.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }
          if (profileSnap.hasError || profileSnap.data == null) {
            return const SizedBox.shrink();
          }
          final refs = profileSnap.data!.refs;
          if (refs.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _openBookSheet(childRefs: refs),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.bookAppointment),
          );
        },
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFB3E5FC), Color(0xFFF8BBD0)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              boxShadow: [
                BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10)),
              ],
            ),
            child: Text(
              l10n.appointmentsTitle,
              style: const TextStyle(color: Color(0xFF1E3A5F), fontSize: 28, fontWeight: FontWeight.w900),
            ),
          ),
          Expanded(
            child: FutureBuilder<
                ({
                  Map<String, dynamic>? profile,
                  List<DocumentReference<Map<String, dynamic>>> refs,
                })>(
              future: _appointmentsBootstrapFuture,
              builder: (context, profileSnapshot) {
                if (profileSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (profileSnapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.homeLoadProfileError,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kSecondaryText),
                      ),
                    ),
                  );
                }
                final data = profileSnapshot.data;
                if (data == null) {
                  return Center(child: Text(l10n.noChildrenLinked));
                }
                final refs = data.refs;
                if (refs.isEmpty) {
                  return Center(child: Text(l10n.noChildrenLinked));
                }

                _ensureSelectedChildInList(refs);

                if (selectedChild == null) {
                  return const Center(child: CircularProgressIndicator());
                }

          return FutureBuilder<Map<String, String>>(
            future: _loadChildLabels(refs, locale),
            builder: (context, labelSnap) {
              final labels = labelSnap.data ?? {};

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(color: Color(0x08000000), blurRadius: 16, offset: Offset(0, 6)),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.child_care_rounded, color: Color(0xFF7AAAD0), size: 28),
                          const SizedBox(width: 14),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<DocumentReference<Map<String, dynamic>>>(
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF4A6572)),
                                style: const TextStyle(color: Color(0xFF1E3A5F), fontSize: 16, fontWeight: FontWeight.w800),
                                dropdownColor: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                value: refs.any((r) => r.path == selectedChild.path)
                                    ? selectedChild
                                    : refs.first,
                                items: refs
                                    .map(
                                      (r) => DropdownMenuItem(
                                        value: r,
                                        child: Text(
                                          labels[r.path] ?? r.id,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    ref.read(selectedChildProvider.notifier).select(v);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('appointments')
                          .where(
                            AppointmentFields.childId,
                            isEqualTo: appointmentChildRefForFlutterFlow(selectedChild),
                          )
                          .snapshots(),
                      builder: (context, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snap.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                l10n.homeLoadProfileError,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: kSecondaryText, fontSize: 15),
                              ),
                            ),
                          );
                        }

                        var docs = snap.data?.docs ?? [];
                        docs = List.of(docs)
                          ..sort((a, b) {
                            final da =
                                (a.data()[AppointmentFields.plannedDate] as Timestamp?)?.toDate();
                            final db =
                                (b.data()[AppointmentFields.plannedDate] as Timestamp?)?.toDate();
                            if (da == null && db == null) return 0;
                            if (da == null) return 1;
                            if (db == null) return -1;
                            return da.compareTo(db);
                          });

                        if (docs.isEmpty &&
                            !_seeding &&
                            !(_seedAttemptedForChild && _seedAttemptedPath == selectedChild.path)) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            _maybeSeedAppointments(selectedChild, docs.length);
                          });
                        }

                        if (docs.isEmpty) {
                          final triedThisChild = _seedAttemptedForChild &&
                              _seedAttemptedPath == selectedChild.path;
                          // Avoid a blank frame: show loading/seeding until this child's seed attempt finished.
                          if (_seeding || !triedThisChild) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(),
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.appointmentsSeeding,
                                    style: const TextStyle(color: kSecondaryText),
                                  ),
                                ],
                              ),
                            );
                          }
                          return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                            future: selectedChild.get(),
                            builder: (context, cSnap) {
                              if (cSnap.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              final birth = _readBirthDate(cSnap.data?.data());
                              if (birth == null) {
                                return Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      l10n.appointmentsSeedMissingBirth,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: kSecondaryText, fontSize: 15),
                                    ),
                                  ),
                                );
                              }
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    l10n.noAppointmentsYet,
                                    style: const TextStyle(color: kSecondaryText, fontSize: 15),
                                  ),
                                ),
                              );
                            },
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                          itemCount: docs.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          itemBuilder: (context, i) {
                            return _AppointmentDashboardCard(
                              doc: docs[i],
                              locale: locale,
                              onAddToCalendar: (name, planned, center) => _addToCalendar(
                                context: context,
                                vaccineName: name,
                                planned: planned,
                                healthCenter: center,
                                childName: labels[selectedChild.path] ?? selectedChild.id,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentDashboardCard extends StatelessWidget {
  const _AppointmentDashboardCard({
    required this.doc,
    required this.locale,
    required this.onAddToCalendar,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final Locale locale;
  final void Function(String vaccineName, DateTime planned, String healthCenter) onAddToCalendar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = doc.data();
    final planned = (data[AppointmentFields.plannedDate] as Timestamp?)?.toDate();
    final statusRaw = (data[AppointmentFields.appointmentStatus] as String?) ?? 'upcoming';
    final statusLabel = localizedAppointmentStatus(l10n, statusRaw);
    final badgeColor = _statusBadgeColor(statusRaw);
    final healthCenter = kAppointmentDefaultHealthCenterDisplay;
    final locationUrl = kAppointmentDefaultLocationUrlDisplay;
    final vaccineField = data[AppointmentFields.vaccineId];
    final locStr = locale.toString();
    final dateLine = planned == null
        ? '⏳ ${l10n.appointmentDateUnknown}'
        : '🕒 ${DateFormat.yMMMEd(locStr).format(_dateOnlyLocal(planned))}';
    final countdown = planned == null ? '' : _appointmentCountdownLine(l10n, planned);

    return AppInteractiveCardBox(
      onTap: () {},
      padding: const EdgeInsets.all(24),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: FutureBuilder<String>(
                    future: _resolveVaccineName(locale, vaccineField, l10n.vaccineDefaultName),
                    builder: (context, snap) => Text(
                      snap.data ?? l10n.vaccineDefaultName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1E3A5F),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.event_rounded, size: 20, color: Color(0xFF7AAAD0)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dateLine.replaceAll('🕒 ', ''),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF4A6572),
                    ),
                  ),
                ),
              ],
            ),
            if (countdown.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: Color(0xFF64748B)),
                    const SizedBox(width: 8),
                    Text(
                      countdown,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FB), // Soft medical blue
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_hospital_rounded, color: Color(0xFF2E86DE), size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.appointmentsHealthCenter,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4A6572),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    healthCenter,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF1E3A5F)),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(locationUrl);
                        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
                        if (!context.mounted || ok) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.couldNotOpenLink)),
                        );
                      },
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: Text(l10n.appointmentsViewLocation, style: const TextStyle(fontWeight: FontWeight.w800)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF2E86DE),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FutureBuilder<String>(
                        future: _resolveVaccineName(locale, vaccineField, l10n.vaccineDefaultName),
                        builder: (context, nameSnap) {
                          final vName = nameSnap.data ?? l10n.vaccineDefaultName;
                          return OutlinedButton.icon(
                            onPressed: planned == null
                                ? null
                                : () {
                                    final p = planned;
                                    onAddToCalendar(vName, p, healthCenter);
                                  },
                            icon: const Icon(Icons.calendar_today_rounded, size: 18),
                            label: Text(l10n.appointmentsAddToCalendar, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            style: OutlinedButton.styleFrom(
                               foregroundColor: const Color(0xFF1E3A5F),
                               side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF64748B),
                            disabledForegroundColor: const Color(0xFF64748B).withValues(alpha: 0.5),
                            side: BorderSide(color: const Color(0xFFE2E8F0).withValues(alpha: 0.5), width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text(l10n.appointmentsChangeCenter, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Tooltip(
                  message: l10n.appointmentsDigitalPass,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                    ),
                    child: const Icon(
                      Icons.qr_code_2_rounded,
                      size: 56,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                iconColor: const Color(0xFF1E3A5F),
                collapsedIconColor: const Color(0xFF64748B),
                title: Text(
                  l10n.appointmentsPreparationTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E3A5F)),
                ),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.appointmentsPreparationBody,
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, height: 1.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}

Future<String> _resolveVaccineName(
  Locale locale,
  dynamic vaccineField,
  String fallback,
) async {
  if (vaccineField is DocumentReference<Map<String, dynamic>>) {
    final d = await vaccineField.get();
    final m = d.data() ?? {};
    return localizedVaccineName(locale, m, fallback);
  }
  if (vaccineField is DocumentReference) {
    final d = await FirebaseFirestore.instance.doc(vaccineField.path).get();
    final m = d.data() ?? {};
    return localizedVaccineName(locale, m, fallback);
  }
  if (vaccineField is String && vaccineField.isNotEmpty) {
    final d = await FirebaseFirestore.instance.collection('vaccines_master').doc(vaccineField).get();
    final m = d.data() ?? {};
    return localizedVaccineName(locale, m, fallback);
  }
  return fallback;
}

class _BookAppointmentSheet extends StatefulWidget {
  const _BookAppointmentSheet({
    required this.childRefs,
    required this.initialDate,
  });

  final List<DocumentReference<Map<String, dynamic>>> childRefs;
  final DateTime initialDate;

  @override
  State<_BookAppointmentSheet> createState() => _BookAppointmentSheetState();
}

class _BookAppointmentSheetState extends State<_BookAppointmentSheet> {
  late DateTime _pickedDate;
  late final Future<QuerySnapshot<Map<String, dynamic>>> _vaccinesFuture;
  late final Future<Map<String, Set<String>>> _reservedFuture;
  DocumentReference<Map<String, dynamic>>? _selectedChild;
  DocumentReference<Map<String, dynamic>>? _selectedVaccineRef;
  String _selectedVaccineName = '';
  final TextEditingController _searchVaccine = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _pickedDate = _dateOnlyLocal(widget.initialDate);
    _vaccinesFuture = FirebaseFirestore.instance.collection('vaccines_master').get();
    _reservedFuture = _loadReservedVaccineIds(widget.childRefs);
    if (widget.childRefs.isNotEmpty) {
      _selectedChild = widget.childRefs.first;
    }
  }

  @override
  void dispose() {
    _searchVaccine.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final first = DateTime.now().subtract(const Duration(days: 1));
    final last = DateTime.now().add(const Duration(days: 365 * 5));
    final d = await showDatePicker(
      context: context,
      initialDate: _pickedDate.isBefore(first) ? first.add(const Duration(days: 1)) : _pickedDate,
      firstDate: first,
      lastDate: last,
      locale: Localizations.localeOf(context),
    );
    if (d != null) setState(() => _pickedDate = _dateOnlyLocal(d));
  }

  Future<void> _submit() async {
    final child = _selectedChild;
    final vaccine = _selectedVaccineRef;
    final l10n = AppLocalizations.of(context)!;
    if (child == null || vaccine == null) {
      setState(() => _error = l10n.selectChildAndVaccineError);
      return;
    }
    final reserved = await _reservedFuture;
    final blocked = reserved[child.path] ?? {};
    if (blocked.contains(vaccine.path)) {
      setState(() => _error = l10n.appointmentsVaccineAlreadyBooked);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final planned = DateTime(_pickedDate.year, _pickedDate.month, _pickedDate.day);
      final ffChild = appointmentChildRefForFlutterFlow(child);
      final vaccineRef = appointmentVaccineRef(vaccine.id);
      final payload = Appointment(
        childRef: ffChild,
        vaccineRef: vaccineRef,
        plannedDate: Timestamp.fromDate(planned),
        appointmentStatus: 'upcoming',
      ).toFirestore();
      await FirebaseFirestore.instance.collection('appointments').add(payload);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.saveAppointmentError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollController) {
        return Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 8),
              decoration: BoxDecoration(
                color: kSecondaryText.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.bookVaccineAppointmentTitle,
                style: TextStyle(
                  fontSize: MediaQuery.sizeOf(context).width < 380 ? 18 : 20,
                  fontWeight: FontWeight.w800,
                  color: kPrimaryText,
                ),
                textAlign: TextAlign.start,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppHintBanner(message: _error!, error: true),
              ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottom),
                children: [
                  Text(l10n.fieldChild, style: TextStyle(color: kSecondaryText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  FutureBuilder<Map<String, String>>(
                    future: _loadChildLabels(widget.childRefs, Localizations.localeOf(ctx)),
                    builder: (context, snap) {
                      final labels = snap.data ?? {};
                      return Column(
                        children: widget.childRefs.map((ref) {
                          final label = labels[ref.path] ?? ref.id;
                          final sel = _selectedChild?.path == ref.path;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: AppCardBox(
                              padding: EdgeInsets.zero,
                              radius: 18,
                              child: ListTile(
                                onTap: () => setState(() => _selectedChild = ref),
                                title: Text(label, textAlign: TextAlign.start),
                                trailing: Icon(
                                  sel ? Icons.check_circle_rounded : Icons.circle_outlined,
                                  color: sel ? kPrimaryBlue : kSecondaryText.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(l10n.fieldVaccine, style: TextStyle(color: kSecondaryText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchVaccine,
                    textAlign: TextAlign.start,
                    decoration: InputDecoration(
                      hintText: l10n.searchVaccineHint,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    future: _vaccinesFuture,
                    builder: (context, vSnap) {
                      if (vSnap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      final q = _searchVaccine.text.trim().toLowerCase();
                      var docs = vSnap.data?.docs ?? [];
                      final loc = Localizations.localeOf(context);
                      if (q.isNotEmpty) {
                        docs = docs.where((d) {
                          final dd = d.data();
                          final name = localizedVaccineName(loc, dd, d.id).toLowerCase();
                          final nameEn = (dd['vaccine_name_en'] as String?)?.toLowerCase() ?? '';
                          final nameAr = (dd['vaccine_name'] as String?)?.toLowerCase() ?? '';
                          return name.contains(q) ||
                              nameEn.contains(q) ||
                              nameAr.contains(q) ||
                              d.id.toLowerCase().contains(q);
                        }).toList();
                      }
                      return FutureBuilder<Map<String, Set<String>>>(
                        future: _reservedFuture,
                        builder: (context, resSnap) {
                          final reserved = resSnap.data ?? {};
                          final child = _selectedChild;
                          final blocked = child == null ? <String>{} : (reserved[child.path] ?? {});
                          docs = docs.where((d) {
                            final path = d.reference.path;
                            return !blocked.contains(path);
                          }).toList();

                          if (docs.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                l10n.vaccinesListEmpty,
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          return AppCardBox(
                            padding: EdgeInsets.zero,
                            radius: 18,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 260),
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: docs.length,
                                itemBuilder: (context, i) {
                                  final doc = docs[i];
                                  final name = localizedVaccineName(
                                    loc,
                                    doc.data(),
                                    doc.id,
                                  );
                                  final vRef = FirebaseFirestore.instance
                                      .collection('vaccines_master')
                                      .doc(doc.id);
                                  final sel = _selectedVaccineRef?.path == vRef.path;
                                  return ListTile(
                                    onTap: () {
                                      setState(() {
                                        _selectedVaccineRef = vRef;
                                        _selectedVaccineName = name;
                                      });
                                    },
                                    title: Text(name, textAlign: TextAlign.start),
                                    trailing: Icon(
                                      sel ? Icons.check_circle_rounded : Icons.circle_outlined,
                                      color: sel ? kPrimaryBlue : kSecondaryText.withValues(alpha: 0.5),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(l10n.fieldDate, style: TextStyle(color: kSecondaryText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  AppCardBox(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    radius: 18,
                    child: ListTile(
                      title: Text(
                        '${_pickedDate.year}-${_pickedDate.month.toString().padLeft(2, '0')}-${_pickedDate.day.toString().padLeft(2, '0')}',
                        textAlign: TextAlign.start,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: _selectedVaccineName.isEmpty
                          ? null
                          : Text(l10n.selectedVaccineLabel(_selectedVaccineName), textAlign: TextAlign.start),
                      trailing: IconButton(
                        icon: const Icon(Icons.calendar_month_rounded, color: kPrimaryBlue),
                        onPressed: _saving ? null : _pickDate,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: kPrimaryBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(l10n.confirmBooking, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<Map<String, Set<String>>> _loadReservedVaccineIds(
  List<DocumentReference<Map<String, dynamic>>> childRefs,
) async {
  final map = <String, Set<String>>{};
  for (final c in childRefs) {
    final ffChild = appointmentChildRefForFlutterFlow(c);
    final q = await FirebaseFirestore.instance
        .collection('appointments')
        .where(AppointmentFields.childId, isEqualTo: ffChild)
        .get();
    final set = <String>{};
    for (final d in q.docs) {
      final vid = d.data()[AppointmentFields.vaccineId];
      if (vid is DocumentReference) {
        set.add(vid.path);
      }
    }
    map[c.path] = set;
  }
  return map;
}

Future<Map<String, String>> _loadChildLabels(
  List<DocumentReference<Map<String, dynamic>>> refs,
  Locale locale,
) async {
  final map = <String, String>{};
  for (final ref in refs) {
    final d = await ref.get();
    final data = d.data() ?? {};
    final name = localizedChildName(locale, data, ref.id);
    if (name != ref.id) {
      map[ref.path] = name;
    } else {
      final nid = (data['national_id'] as String?)?.trim();
      map[ref.path] = (nid != null && nid.isNotEmpty) ? nid : ref.id;
    }
  }
  return map;
}
