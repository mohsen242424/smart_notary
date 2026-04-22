import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/appointment.dart';
import '../l10n/bilingual_fields.dart';
import '../l10n/format_helpers.dart';
import '../l10n/vaccine_countdown.dart';
import '../providers/settings_providers.dart';
import '../theme/brand_colors.dart';
import '../widgets/child_certificates_panel.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TOP-LEVEL HELPERS
// ─────────────────────────────────────────────────────────────────────────────

String? _extractId(dynamic field) {
  if (field is DocumentReference) return field.id;
  if (field is String && field.isNotEmpty) return field;
  return null;
}

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────────────────────────────────────

class _VaccineItem {
  _VaccineItem({
    required this.vaccineId,
    required this.vaccineFields,
    required this.targetMonth,
    required this.dueDate,
    required this.status,
    this.actualDate,
    this.appointmentDocId,
    this.plannedTs,
  });

  final String vaccineId;

  /// Subset of `vaccines_master` fields for [localizedVaccineName] / [localizedVaccineDescription].
  final Map<String, dynamic> vaccineFields;
  final int targetMonth;
  final DateTime dueDate;

  /// 'taken' | 'completed' | 'overdue' | 'upcoming' | 'scheduled' | 'postponed'
  final String status;
  final DateTime? actualDate;
  final String? appointmentDocId;
  final Timestamp? plannedTs;

  bool get isTaken => status == 'taken' || status == 'completed';
  bool get isOverdue => status == 'overdue';
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────────────────

class ChildDetailPage extends StatefulWidget {
  const ChildDetailPage({
    super.key,
    required this.childRef,
    this.fallbackChildName,
    this.fallbackNationalId,
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final String? fallbackChildName;
  final String? fallbackNationalId;

  @override
  State<ChildDetailPage> createState() => _ChildDetailPageState();
}

class _ChildDetailPageState extends State<ChildDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  // ── Static helpers ────────────────────────────────────────────────────────

  static String _field(Map<String, dynamic> d, List<String> keys, String fb) {
    for (final k in keys) {
      final v = (d[k] as String?)?.trim();
      if (v != null && v.isNotEmpty) return v;
    }
    return fb;
  }

  static DateTime? _readDate(Map<String, dynamic> d) {
    for (final k in ['birth_date', 'date_of_birth', 'dob']) {
      final raw = d[k];
      if (raw is Timestamp) return raw.toDate();
      if (raw is DateTime) return raw;
      if (raw is String && raw.trim().isNotEmpty) {
        final p = DateTime.tryParse(raw.trim());
        if (p != null) return p;
      }
    }
    return null;
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fbChild = widget.fallbackChildName ?? l10n.childFallbackName;
    final fbNid = widget.fallbackNationalId ?? l10n.notAvailable;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.childRef.snapshots(),
      builder: (context, snap) {
        final d = snap.data?.data() ?? {};
        final locale = Localizations.localeOf(context);
        final childName = localizedChildName(locale, d, fbChild);
        final nationalId = _field(d, [
          'child_national_id',
          'national_id',
        ], fbNid);
        final gender = (d['child_gender'] as String?)?.trim() ?? '';
        final bloodType = localizedBloodType(locale, d);
        final birthDate = _readDate(d);

        return Scaffold(
          backgroundColor: kPrimaryBackground,
          body: Column(
            children: [
              _ProfileHeader(
                childName: childName,
                nationalId: nationalId,
                gender: gender,
                bloodType: bloodType,
                ageLabel: formatChildAge(context, birthDate),
                tabs: _tabs,
                onBack: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _VaccinesTab(
                      childRef: widget.childRef,
                      birthDate: birthDate,
                    ),
                    _CertificatesTab(childRef: widget.childRef),
                    _AppointmentsTab(childRef: widget.childRef),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROFILE HEADER
// ─────────────────────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.childName,
    required this.nationalId,
    required this.gender,
    required this.bloodType,
    required this.ageLabel,
    required this.tabs,
    required this.onBack,
  });

  final String childName, nationalId, gender, bloodType, ageLabel;
  final TabController tabs;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final top = MediaQuery.of(context).padding.top;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB3E5FC), Color(0xFFF8BBD0)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: top + 4),

          // Back button row
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF1E3A5F),
                size: 22,
              ),
            ),
          ),

          // Profile card row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Text info ──────────────────────────────────────
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        childName,
                        style: const TextStyle(
                          color: Color(0xFF1E3A5F),
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.fieldNationalId,
                            style: const TextStyle(
                              color: Color(0xFF4A6572),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.badge_rounded,
                                color: Color(0xFF4A6572),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  nationalId,
                                  style: const TextStyle(
                                    color: Color(0xFF4A6572),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Info chips row
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (bloodType.isNotEmpty)
                            Tooltip(
                              message: l10n.fieldBloodType,
                              child: _InfoChip(
                                icon: Icons.bloodtype_rounded,
                                label: bloodType,
                                iconColor: const Color(0xFFE53935),
                                bgColor: Colors.white.withValues(alpha: 0.5),
                                textColor: const Color(0xFF1E3A5F),
                              ),
                            ),
                          _InfoChip(
                            icon: Icons.cake_rounded,
                            label: ageLabel,
                            iconColor: const Color(0xFF283593),
                            bgColor: Colors.white.withValues(alpha: 0.5),
                            textColor: const Color(0xFF1E3A5F),
                          ),
                          if (isMaleGender(gender))
                            _InfoChip(
                              icon: Icons.boy_rounded,
                              label: l10n.genderMale,
                              iconColor: const Color(0xFF1565C0),
                              bgColor: Colors.white.withValues(alpha: 0.5),
                              textColor: const Color(0xFF1E3A5F),
                            )
                          else if (isFemaleGender(gender))
                            _InfoChip(
                              icon: Icons.girl_rounded,
                              label: l10n.genderFemale,
                              iconColor: const Color(0xFFC2185B),
                              bgColor: Colors.white.withValues(alpha: 0.5),
                              textColor: const Color(0xFF1E3A5F),
                            )
                          else if (gender.isNotEmpty)
                            Tooltip(
                              message: l10n.fieldGender,
                              child: _InfoChip(
                                icon: Icons.person_outline_rounded,
                                label: localizedGenderLabel(l10n, gender),
                                iconColor: const Color(0xFF283593),
                                bgColor: Colors.white.withValues(alpha: 0.5),
                                textColor: const Color(0xFF1E3A5F),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // ── Gender avatar ──────────────────────────────────
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 16,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    isMaleGender(gender)
                        ? Icons.boy_rounded
                        : isFemaleGender(gender)
                        ? Icons.girl_rounded
                        : Icons.child_care_rounded,
                    color: const Color(0xFF7AAAD0),
                    size: 54,
                  ),
                ),
              ],
            ),
          ),

          // TabBar
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(32),
            ),
            child: TabBar(
              controller: tabs,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              labelPadding: EdgeInsets.zero,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              labelColor: const Color(0xFF1E3A5F),
              unselectedLabelColor: const Color(
                0xFF4A6572,
              ).withValues(alpha: 0.8),
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              tabs: [
                Tab(text: l10n.childDetailTabVaccines),
                Tab(text: l10n.childDetailTabCertificates),
                Tab(text: l10n.childDetailTabAppointments),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    required this.textColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VACCINES TAB — schedule-driven logic
// ─────────────────────────────────────────────────────────────────────────────

class _VaccinesTab extends ConsumerStatefulWidget {
  const _VaccinesTab({required this.childRef, required this.birthDate});

  final DocumentReference<Map<String, dynamic>> childRef;
  final DateTime? birthDate;

  @override
  ConsumerState<_VaccinesTab> createState() => _VaccinesTabState();
}

class _VaccinesTabState extends ConsumerState<_VaccinesTab> {
  Future<List<_VaccineItem>>? _scheduleFuture;

  @override
  void initState() {
    super.initState();
    final birth = widget.birthDate;
    if (birth != null) {
      _scheduleFuture = _VaccinesTabState._buildSchedule(
        widget.childRef,
        birth,
      );
    }
  }

  @override
  void didUpdateWidget(_VaccinesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final birth = widget.birthDate;
    if (oldWidget.childRef != widget.childRef || oldWidget.birthDate != birth) {
      if (birth != null) {
        _scheduleFuture = _VaccinesTabState._buildSchedule(
          widget.childRef,
          birth,
        );
      } else {
        _scheduleFuture = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = ref.watch(localeProvider).languageCode;

    if (widget.birthDate == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded, color: kWarning, size: 56),
              const SizedBox(height: 14),
              Text(
                l10n.birthDateMissing,
                style: const TextStyle(
                  color: kPrimaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.birthDateRequiredHint,
                style: const TextStyle(color: kSecondaryText),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return FutureBuilder<List<_VaccineItem>>(
      future: _scheduleFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text(l10n.errorLoadingSchedule));
        }

        final items = snap.data ?? [];
        final taken = items.where((i) => i.isTaken).toList();
        final overdue = items.where((i) => i.isOverdue).toList();
        final pending = items.where((i) => !i.isTaken && !i.isOverdue).toList();

        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.vaccines_outlined,
                    color: kSecondaryText.withValues(alpha: 0.4),
                    size: 56,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.noVaccinesRegistered,
                    style: const TextStyle(color: kSecondaryText, fontSize: 15),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          key: ValueKey<String>(localeCode),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Stats banner
            _StatsBanner(
              taken: taken.length,
              overdue: overdue.length,
              upcoming: pending.length,
            ),
            const SizedBox(height: 18),

            if (overdue.isNotEmpty) ...[
              _GroupLabel(
                title: l10n.groupOverdue,
                icon: Icons.error_outline_rounded,
                color: kError,
              ),
              const SizedBox(height: 10),
              for (final item in overdue) ...[
                _VaccineCard(item: item),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
            ],

            if (pending.isNotEmpty) ...[
              _GroupLabel(
                title: l10n.groupUpcoming,
                icon: Icons.schedule_rounded,
                color: kWarning,
              ),
              const SizedBox(height: 10),
              for (final item in pending) ...[
                _VaccineCard(item: item),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
            ],

            if (taken.isNotEmpty) ...[
              _GroupLabel(
                title: l10n.groupCompleted,
                icon: Icons.check_circle_outline_rounded,
                color: kSuccess,
              ),
              const SizedBox(height: 10),
              for (final item in taken) ...[
                _VaccineCard(item: item),
                const SizedBox(height: 10),
              ],
            ],
          ],
        );
      },
    );
  }

  /// Fetches vaccines_master + history + appointments, merges into a schedule.
  static Future<List<_VaccineItem>> _buildSchedule(
    DocumentReference<Map<String, dynamic>> childRef,
    DateTime birthDate,
  ) async {
    final fs = FirebaseFirestore.instance;
    final now = DateTime.now();

    // Parallel fetch
    final ffChild = appointmentChildRefForFlutterFlow(childRef);
    final snaps = await Future.wait<QuerySnapshot<Map<String, dynamic>>>([
      fs.collection('vaccines_master').get(),
      fs
          .collection('vaccination_history')
          .where('child_id', isEqualTo: childRef)
          .get(),
      fs
          .collection('appointments')
          .where(AppointmentFields.childId, isEqualTo: ffChild)
          .get(),
    ]);
    final masterSnap = snaps[0];
    final histSnap = snaps[1];
    final apptSnap = snaps[2];

    // Build lookup maps  (vaccineId → first matching doc)
    final histByVax = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in histSnap.docs) {
      final id = _extractId(doc.data()['vaccine_id']);
      if (id != null) histByVax.putIfAbsent(id, () => doc);
    }
    final apptByVax = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in apptSnap.docs) {
      final id = _extractId(doc.data()[AppointmentFields.vaccineId]);
      if (id != null) apptByVax.putIfAbsent(id, () => doc);
    }

    final schedule = <_VaccineItem>[];

    for (final vDoc in masterSnap.docs) {
      final vd = vDoc.data();
      final targetMonth = (vd['target_month'] as num?)?.toInt() ?? 0;
      final vaccineFields = Map<String, dynamic>.from(vd);

      // Calculate due date: birthDate + targetMonth months
      final rawM = birthDate.month + targetMonth;
      final dueDate = DateTime(
        birthDate.year + (rawM - 1) ~/ 12,
        (rawM - 1) % 12 + 1,
        birthDate.day,
      );

      // 1. Already taken in history
      final hist = histByVax[vDoc.id];
      if (hist != null) {
        schedule.add(
          _VaccineItem(
            vaccineId: vDoc.id,
            vaccineFields: vaccineFields,
            targetMonth: targetMonth,
            dueDate: dueDate,
            status: 'taken',
            actualDate: (hist.data()['date_given'] as Timestamp?)?.toDate(),
          ),
        );
        continue;
      }

      // 2. Appointment scheduled
      final appt = apptByVax[vDoc.id];
      if (appt != null) {
        final apptData = appt.data();
        final plannedTs = apptData[AppointmentFields.plannedDate] as Timestamp?;
        final plannedDt = plannedTs?.toDate();
        final apptStatus =
            (apptData[AppointmentFields.appointmentStatus] as String?)
                ?.toLowerCase() ??
            'upcoming';
        final isOverdue = plannedDt != null
            ? plannedDt.isBefore(now)
            : dueDate.isBefore(now);
        schedule.add(
          _VaccineItem(
            vaccineId: vDoc.id,
            vaccineFields: vaccineFields,
            targetMonth: targetMonth,
            dueDate: dueDate,
            status: isOverdue ? 'overdue' : apptStatus,
            appointmentDocId: appt.id,
            plannedTs: plannedTs,
          ),
        );
        continue;
      }

      // 3. No record — derive from schedule
      schedule.add(
        _VaccineItem(
          vaccineId: vDoc.id,
          vaccineFields: vaccineFields,
          targetMonth: targetMonth,
          dueDate: dueDate,
          status: dueDate.isBefore(now) ? 'overdue' : 'upcoming',
        ),
      );
    }

    schedule.sort((a, b) => a.targetMonth.compareTo(b.targetMonth));
    return schedule;
  }
}

// ── Stats banner ──────────────────────────────────────────────────────────────

class _StatsBanner extends StatelessWidget {
  const _StatsBanner({
    required this.taken,
    required this.overdue,
    required this.upcoming,
  });

  final int taken, overdue, upcoming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        _StatCell(count: taken, label: l10n.statCompleted, color: kSuccess),
        const SizedBox(width: 8),
        _StatCell(count: overdue, label: l10n.statOverdue, color: kError),
        const SizedBox(width: 8),
        _StatCell(count: upcoming, label: l10n.statUpcoming, color: kWarning),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.count,
    required this.label,
    required this.color,
  });
  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Group label ───────────────────────────────────────────────────────────────

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(color: color.withValues(alpha: 0.2), thickness: 1.5),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Divider(color: color.withValues(alpha: 0.2), thickness: 1.5),
        ),
      ],
    );
  }
}

// ── Vaccine card ──────────────────────────────────────────────────────────────

class _VaccineCard extends StatelessWidget {
  const _VaccineCard({required this.item});
  final _VaccineItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final vaccineTitle = localizedVaccineName(
      locale,
      item.vaccineFields,
      item.vaccineId,
    );
    final vaccineDescription = localizedVaccineDescription(
      locale,
      item.vaccineFields,
    );
    final exactDate = item.dueDate;
    final countdownColor = vaccineCountdownUrgencyColor(
      exactDate: exactDate,
      now: DateTime.now(),
      isTaken: item.isTaken,
    );
    final color = item.isTaken
        ? kSuccess
        : item.isOverdue
        ? kError
        : kWarning;
    final statusText = item.isTaken
        ? l10n.vaccineStatusTaken
        : item.isOverdue
        ? l10n.vaccineStatusOverdue
        : l10n.vaccineStatusUpcoming;
    final statusIcon = item.isTaken
        ? Icons.check_circle_rounded
        : item.isOverdue
        ? Icons.error_rounded
        : Icons.schedule_rounded;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Accent strip
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(24),
                  bottomStart: Radius.circular(24),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header row
                    Row(
                      children: [
                        // Status chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, color: color, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                statusText,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Month badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            l10n.monthTarget(item.targetMonth),
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withValues(alpha: 0.1),
                          ),
                          child: Icon(
                            Icons.vaccines_rounded,
                            color: color,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Vaccine name
                    Text(
                      vaccineTitle,
                      style: const TextStyle(
                        color: Color(0xFF1E3A5F),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    // Description
                    if (vaccineDescription?.isNotEmpty == true) ...[
                      const SizedBox(height: 6),
                      Text(
                        vaccineDescription!,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      vaccineScheduleDateLine(context, exactDate),
                      style: const TextStyle(
                        color: Color(0xFF334155),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vaccineCountdownText(
                        context,
                        exactDate,
                        isTaken: item.isTaken,
                      ),
                      style: TextStyle(
                        color: countdownColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.start,
                    ),
                    if (item.isTaken) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.event_available_rounded,
                              color: Color(0xFF64748B),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${l10n.vaccineDateGivenPrefix} ${formatMediumDate(context, item.actualDate)}',
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Action buttons (only for non-taken vaccines)
                    if (!item.isTaken) ...[
                      const SizedBox(height: 14),
                      if (item.isOverdue)
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: item.appointmentDocId == null
                                ? null
                                : () async {
                                    await FirebaseFirestore.instance
                                        .collection('appointments')
                                        .doc(item.appointmentDocId)
                                        .update({
                                          AppointmentFields.lastReminderDate:
                                              FieldValue.serverTimestamp(),
                                        });
                                  },
                            icon: const Icon(
                              Icons.report_problem_rounded,
                              size: 18,
                            ),
                            label: Text(
                              l10n.reportDelay,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kError,
                              side: BorderSide(
                                color: kError.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: item.appointmentDocId == null
                                ? null
                                : () async {
                                    final next =
                                        (item.plannedTs?.toDate() ??
                                                item.dueDate)
                                            .add(const Duration(days: 7));
                                    await FirebaseFirestore.instance
                                        .collection('appointments')
                                        .doc(item.appointmentDocId)
                                        .update({
                                          AppointmentFields.plannedDate:
                                              Timestamp.fromDate(next),
                                          AppointmentFields.appointmentStatus:
                                              'postponed',
                                          AppointmentFields.lastReminderDate:
                                              FieldValue.serverTimestamp(),
                                        });
                                  },
                            icon: const Icon(
                              Icons.event_repeat_rounded,
                              size: 18,
                            ),
                            label: Text(
                              l10n.postponeAppointment,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A5F),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                    ],
                    if (!item.isTaken) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 44,
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF64748B),
                            disabledForegroundColor: const Color(
                              0xFF64748B,
                            ).withValues(alpha: 0.5),
                            side: const BorderSide(
                              color: Color(0xFFE2E8F0),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            l10n.vaccineBookDifferentAppointment,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CERTIFICATES TAB
// ─────────────────────────────────────────────────────────────────────────────

class _CertificatesTab extends StatelessWidget {
  const _CertificatesTab({required this.childRef});
  final DocumentReference<Map<String, dynamic>> childRef;

  @override
  Widget build(BuildContext context) {
    return ChildCertificatesPanel(childRef: childRef);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// APPOINTMENTS TAB
// ─────────────────────────────────────────────────────────────────────────────

class _AppointmentsTab extends StatelessWidget {
  const _AppointmentsTab({required this.childRef});
  final DocumentReference<Map<String, dynamic>> childRef;

  @override
  Widget build(BuildContext context) {
    final ffChild = appointmentChildRefForFlutterFlow(childRef);
    final stream = FirebaseFirestore.instance
        .collection('appointments')
        .where(AppointmentFields.childId, isEqualTo: ffChild)
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final l10n = AppLocalizations.of(context)!;

        if (docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_busy_outlined,
                    color: kSecondaryText.withValues(alpha: 0.4),
                    size: 56,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.noAppointmentsYet,
                    style: const TextStyle(color: kSecondaryText, fontSize: 15),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          separatorBuilder: (context, i) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final data = docs[i].data();
            final plannedDate =
                (data[AppointmentFields.plannedDate] as Timestamp?)?.toDate();
            final status =
                (data[AppointmentFields.appointmentStatus] as String?) ??
                'upcoming';
            return _AppointmentRow(
              date: formatMediumDate(context, plannedDate),
              status: status,
            );
          },
        );
      },
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({required this.date, required this.status});
  final String date, status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final Color color;
    final String label;
    final IconData icon;

    switch (status.toLowerCase()) {
      case 'completed':
      case 'done':
        color = kSuccess;
        label = l10n.apptStatusCompleted;
        icon = Icons.check_circle_outline_rounded;
        break;
      case 'cancelled':
        color = kError;
        label = l10n.apptStatusCancelled;
        icon = Icons.cancel_outlined;
        break;
      case 'overdue':
        color = kError;
        label = l10n.apptStatusOverdue;
        icon = Icons.error_outline_rounded;
        break;
      case 'missed':
        color = kError;
        label = l10n.apptStatusMissed;
        icon = Icons.event_busy_outlined;
        break;
      case 'scheduled':
        color = kPrimaryBlue;
        label = l10n.apptStatusScheduled;
        icon = Icons.event_available_outlined;
        break;
      case 'postponed':
        color = kWarning;
        label = l10n.apptStatusPostponed;
        icon = Icons.update_rounded;
        break;
      default:
        color = kPrimaryBlue;
        label = l10n.apptStatusUpcoming;
        icon = Icons.event_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 13),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Date
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                date,
                style: const TextStyle(
                  color: kPrimaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.apptDateLabel,
                style: const TextStyle(color: kSecondaryText, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Icon circle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.1),
            ),
            child: Icon(Icons.event_note_outlined, color: color, size: 22),
          ),
        ],
      ),
    );
  }
}
