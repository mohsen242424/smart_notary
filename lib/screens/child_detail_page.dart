import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/brand_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TOP-LEVEL HELPERS
// ─────────────────────────────────────────────────────────────────────────────

String _formatDateAr(DateTime? date) {
  if (date == null) return '-';
  const months = <int, String>{
    1: 'يناير', 2: 'فبراير', 3: 'مارس',  4: 'أبريل',
    5: 'مايو',  6: 'يونيو',  7: 'يوليو', 8: 'أغسطس',
    9: 'سبتمبر', 10: 'أكتوبر', 11: 'نوفمبر', 12: 'ديسمبر',
  };
  return '${date.day} ${months[date.month] ?? ''} ${date.year}';
}

String? _extractId(dynamic field) {
  if (field is DocumentReference) return field.id;
  if (field is String && field.isNotEmpty) return field;
  return null;
}

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────────────────────────────────────

class _VaccineItem {
  const _VaccineItem({
    required this.vaccineId,
    required this.vaccineName,
    required this.targetMonth,
    required this.dueDate,
    required this.status,
    this.description,
    this.actualDate,
    this.appointmentDocId,
    this.plannedTs,
  });

  final String vaccineId;
  final String vaccineName;
  final int targetMonth;
  final DateTime dueDate;

  /// 'taken' | 'completed' | 'overdue' | 'upcoming' | 'scheduled' | 'postponed'
  final String status;
  final String? description;
  final DateTime? actualDate;
  final String? appointmentDocId;
  final Timestamp? plannedTs;

  bool get isTaken   => status == 'taken' || status == 'completed';
  bool get isOverdue => status == 'overdue';
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────────────────

class ChildDetailPage extends StatefulWidget {
  const ChildDetailPage({
    super.key,
    required this.childRef,
    this.fallbackChildName = 'طفل',
    this.fallbackNationalId = 'غير متوفر',
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final String fallbackChildName;
  final String fallbackNationalId;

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

  static String _ageLabel(DateTime? bd) {
    if (bd == null) return 'غير متوفر';
    final now = DateTime.now();
    var y = now.year - bd.year;
    var m = now.month - bd.month;
    if (now.day < bd.day) m--;
    if (m < 0) { y--; m += 12; }
    if (y <= 0) {
      if (m <= 1) return 'أقل من شهر';
      return '$m ${m <= 10 ? 'أشهر' : 'شهراً'}';
    }
    if (m == 0) return y == 1 ? 'سنة واحدة' : '$y ${y <= 10 ? 'سنوات' : 'سنة'}';
    final yText = y == 1 ? 'سنة' : '$y سنوات';
    final mText = m == 1 ? 'شهر' : '$m أشهر';
    return '$yText و $mText';
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: widget.childRef.snapshots(),
      builder: (context, snap) {
        final d           = snap.data?.data() ?? {};
        final childName   = _field(d, ['child_name', 'name', 'display_name'], widget.fallbackChildName);
        final nationalId  = _field(d, ['child_national_id', 'national_id'], widget.fallbackNationalId);
        final gender      = (d['child_gender'] as String?)?.trim() ?? '';
        final bloodType   = (d['blood_type'] as String?)?.trim() ?? '';
        final birthDate   = _readDate(d);

        return Scaffold(
          backgroundColor: kPrimaryBackground,
          body: Column(
            children: [
              _ProfileHeader(
                childName:  childName,
                nationalId: nationalId,
                gender:     gender,
                bloodType:  bloodType,
                ageLabel:   _ageLabel(birthDate),
                tabs:       _tabs,
                onBack:     () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _VaccinesTab(childRef: widget.childRef, birthDate: birthDate),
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

  bool get _isMale   => gender == 'ذكر';
  bool get _isFemale => gender == 'انثى' || gender == 'أنثى';

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E86DE), Color(0xFF35C38F)],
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
                color: Colors.white,
                size: 20,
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
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.badge_outlined, color: Colors.white70, size: 14),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              nationalId,
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Info chips row
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (bloodType.isNotEmpty)
                            _InfoChip(
                              icon: Icons.bloodtype_outlined,
                              label: bloodType,
                              iconColor: const Color(0xFFFF8A80),
                            ),
                          _InfoChip(
                            icon: Icons.cake_outlined,
                            label: ageLabel,
                            iconColor: Colors.white70,
                          ),
                          if (_isMale)
                            _InfoChip(
                              icon: Icons.boy_rounded,
                              label: 'ذكر',
                              iconColor: const Color(0xFF90CAF9),
                            )
                          else if (_isFemale)
                            _InfoChip(
                              icon: Icons.girl_rounded,
                              label: 'أنثى',
                              iconColor: const Color(0xFFF48FB1),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // ── Gender avatar ──────────────────────────────────
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    _isMale
                        ? Icons.boy_rounded
                        : _isFemale
                            ? Icons.girl_rounded
                            : Icons.child_care_rounded,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ],
            ),
          ),

          // TabBar
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(28),
            ),
            child: TabBar(
              controller: tabs,
              labelColor: const Color(0xFF2E86DE),
              unselectedLabelColor: Colors.white70,
              dividerColor: Colors.transparent,
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              tabs: const [
                Tab(text: 'التطعيمات'),
                Tab(text: 'الشهادات'),
                Tab(text: 'المواعيد'),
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
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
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

class _VaccinesTab extends StatelessWidget {
  const _VaccinesTab({required this.childRef, required this.birthDate});

  final DocumentReference<Map<String, dynamic>> childRef;
  final DateTime? birthDate;

  @override
  Widget build(BuildContext context) {
    if (birthDate == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded, color: kWarning, size: 56),
              const SizedBox(height: 14),
              const Text(
                'تاريخ الميلاد غير متوفر',
                style: TextStyle(
                  color: kPrimaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'يجب إضافة تاريخ الميلاد لحساب جدول التطعيم',
                style: TextStyle(color: kSecondaryText),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return FutureBuilder<List<_VaccineItem>>(
      future: _buildSchedule(childRef, birthDate!),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return const Center(child: Text('حدث خطأ أثناء تحميل جدول التطعيم'));
        }

        final items   = snap.data ?? [];
        final taken   = items.where((i) => i.isTaken).toList();
        final overdue = items.where((i) => i.isOverdue).toList();
        final pending = items.where((i) => !i.isTaken && !i.isOverdue).toList();

        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.vaccines_outlined,
                      color: kSecondaryText.withValues(alpha: 0.4), size: 56),
                  const SizedBox(height: 14),
                  const Text('لا توجد تطعيمات مسجلة',
                      style: TextStyle(color: kSecondaryText, fontSize: 15)),
                ],
              ),
            ),
          );
        }

        return ListView(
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
              _GroupLabel(title: 'متأخرة', icon: Icons.error_outline_rounded, color: kError),
              const SizedBox(height: 10),
              for (final item in overdue) ...[
                _VaccineCard(item: item),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
            ],

            if (pending.isNotEmpty) ...[
              _GroupLabel(title: 'قادمة', icon: Icons.schedule_rounded, color: kWarning),
              const SizedBox(height: 10),
              for (final item in pending) ...[
                _VaccineCard(item: item),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
            ],

            if (taken.isNotEmpty) ...[
              _GroupLabel(
                title: 'مكتملة',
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
    final snaps = await Future.wait<QuerySnapshot<Map<String, dynamic>>>([
      fs.collection('vaccines_master').get(),
      fs.collection('vaccination_history').where('child_id', isEqualTo: childRef).get(),
      fs.collection('appointments').where('child_id', isEqualTo: childRef).get(),
    ]);
    final masterSnap  = snaps[0];
    final histSnap    = snaps[1];
    final apptSnap    = snaps[2];

    // Build lookup maps  (vaccineId → first matching doc)
    final histByVax = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in histSnap.docs) {
      final id = _extractId(doc.data()['vaccine_id']);
      if (id != null) histByVax.putIfAbsent(id, () => doc);
    }
    final apptByVax = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    for (final doc in apptSnap.docs) {
      final id = _extractId(doc.data()['vaccine_id']);
      if (id != null) apptByVax.putIfAbsent(id, () => doc);
    }

    final schedule = <_VaccineItem>[];

    for (final vDoc in masterSnap.docs) {
      final vd          = vDoc.data();
      final name        = (vd['vaccine_name'] as String?)?.trim() ?? vDoc.id;
      final targetMonth = (vd['target_month'] as num?)?.toInt() ?? 0;
      final description = (vd['description'] as String?)?.trim();

      // Calculate due date: birthDate + targetMonth months
      final rawM   = birthDate.month + targetMonth;
      final dueDate = DateTime(
        birthDate.year + (rawM - 1) ~/ 12,
        (rawM - 1) % 12 + 1,
        birthDate.day,
      );

      // 1. Already taken in history
      final hist = histByVax[vDoc.id];
      if (hist != null) {
        schedule.add(_VaccineItem(
          vaccineId:   vDoc.id,
          vaccineName: name,
          targetMonth: targetMonth,
          dueDate:     dueDate,
          status:      'taken',
          description: description,
          actualDate:  (hist.data()['date_given'] as Timestamp?)?.toDate(),
        ));
        continue;
      }

      // 2. Appointment scheduled
      final appt = apptByVax[vDoc.id];
      if (appt != null) {
        final apptData    = appt.data();
        final plannedTs   = apptData['planned_date'] as Timestamp?;
        final plannedDt   = plannedTs?.toDate();
        final apptStatus  = (apptData['appointment_status'] as String?)?.toLowerCase() ?? 'upcoming';
        final isOverdue   = plannedDt != null ? plannedDt.isBefore(now) : dueDate.isBefore(now);
        schedule.add(_VaccineItem(
          vaccineId:        vDoc.id,
          vaccineName:      name,
          targetMonth:      targetMonth,
          dueDate:          dueDate,
          status:           isOverdue ? 'overdue' : apptStatus,
          description:      description,
          appointmentDocId: appt.id,
          plannedTs:        plannedTs,
        ));
        continue;
      }

      // 3. No record — derive from schedule
      schedule.add(_VaccineItem(
        vaccineId:   vDoc.id,
        vaccineName: name,
        targetMonth: targetMonth,
        dueDate:     dueDate,
        status:      dueDate.isBefore(now) ? 'overdue' : 'upcoming',
        description: description,
      ));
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
    return Row(
      children: [
        _StatCell(count: taken,   label: 'مكتملة', color: kSuccess),
        const SizedBox(width: 8),
        _StatCell(count: overdue, label: 'متأخرة', color: kError),
        const SizedBox(width: 8),
        _StatCell(count: upcoming, label: 'قادمة',  color: kWarning),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.count, required this.label, required this.color});
  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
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
        Expanded(child: Divider(color: color.withValues(alpha: 0.3), thickness: 1)),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 5),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: color.withValues(alpha: 0.3), thickness: 1)),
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
    final color      = item.isTaken ? kSuccess : item.isOverdue ? kError : kWarning;
    final statusText = item.isTaken ? 'مأخوذ'  : item.isOverdue ? 'متأخر' : 'قادم';
    final statusIcon = item.isTaken
        ? Icons.check_circle_outline_rounded
        : item.isOverdue
            ? Icons.error_outline_rounded
            : Icons.schedule_rounded;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Accent strip (leading = right in RTL)
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(18),
                  bottomStart: Radius.circular(18),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header row
                    Row(
                      children: [
                        // Status chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, color: color, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                statusText,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Month badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F4F8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'الشهر ${item.targetMonth}',
                            style: const TextStyle(
                              color: kSecondaryText,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withValues(alpha: 0.1),
                          ),
                          child: Icon(Icons.vaccines_rounded, color: color, size: 19),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Vaccine name
                    Text(
                      item.vaccineName,
                      style: const TextStyle(
                        color: kPrimaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.end,
                    ),
                    // Description
                    if (item.description?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.description!,
                        style: const TextStyle(color: kSecondaryText, fontSize: 12),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    // Date row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          item.isTaken
                              ? _formatDateAr(item.actualDate)
                              : _formatDateAr(item.plannedTs?.toDate() ?? item.dueDate),
                          style: const TextStyle(color: kSecondaryText, fontSize: 12),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          item.isTaken
                              ? Icons.event_available_rounded
                              : Icons.event_rounded,
                          color: kSecondaryText,
                          size: 14,
                        ),
                      ],
                    ),
                    // Action buttons (only for non-taken vaccines)
                    if (!item.isTaken) ...[
                      const SizedBox(height: 10),
                      if (item.isOverdue)
                        SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: item.appointmentDocId == null
                                ? null
                                : () async {
                                    await FirebaseFirestore.instance
                                        .collection('appointments')
                                        .doc(item.appointmentDocId)
                                        .update({
                                      'last_reminder_date': FieldValue.serverTimestamp(),
                                    });
                                  },
                            icon: const Icon(Icons.report_problem_outlined, size: 15),
                            label: const Text('إبلاغ عن التأخير'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kError,
                              side: const BorderSide(color: kError),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: item.appointmentDocId == null
                                ? null
                                : () async {
                                    final next =
                                        (item.plannedTs?.toDate() ?? item.dueDate)
                                            .add(const Duration(days: 7));
                                    await FirebaseFirestore.instance
                                        .collection('appointments')
                                        .doc(item.appointmentDocId)
                                        .update({
                                      'planned_date': Timestamp.fromDate(next),
                                      'appointment_status': 'postponed',
                                      'last_reminder_date': FieldValue.serverTimestamp(),
                                    });
                                  },
                            icon: const Icon(Icons.event_repeat_rounded, size: 15),
                            label: const Text('تأجيل الموعد'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
    final stream = FirebaseFirestore.instance
        .collection('vaccination_history')
        .where('child_id', isEqualTo: childRef)
        .where('status', whereIn: const ['taken', 'completed'])
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        final doc          = snapshot.data?.docs.isNotEmpty == true
            ? snapshot.data!.docs.first
            : null;
        final data         = doc?.data();
        final qrData       = (data?['qr_code_data'] as String?)?.trim();
        final verifyStatus = (data?['status'] as String?)?.trim();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            children: [
              // Gradient header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2E86DE), Color(0xFF35C38F)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'شهادة التطعيم',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        verifyStatus?.isNotEmpty == true
                            ? verifyStatus!
                            : 'في انتظار اكتمال التطعيمات',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // QR code card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F6FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Icon(Icons.qr_code_2, size: 140, color: kPrimaryBlue),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (qrData?.isNotEmpty == true)
                      Text(
                        qrData!,
                        style: const TextStyle(
                          color: kSecondaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.center,
                      )
                    else ...[
                      const Text(
                        'لا يوجد رمز QR بعد',
                        style: TextStyle(
                          color: kSecondaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'سيظهر الرمز بعد اكتمال التطعيمات',
                        style: TextStyle(color: kSecondaryText, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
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
// APPOINTMENTS TAB
// ─────────────────────────────────────────────────────────────────────────────

class _AppointmentsTab extends StatelessWidget {
  const _AppointmentsTab({required this.childRef});
  final DocumentReference<Map<String, dynamic>> childRef;

  @override
  Widget build(BuildContext context) {
    final stream = FirebaseFirestore.instance
        .collection('appointments')
        .where('child_id', isEqualTo: childRef)
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];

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
                  const Text(
                    'لا توجد مواعيد حالياً',
                    style: TextStyle(color: kSecondaryText, fontSize: 15),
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
            final data        = docs[i].data();
            final plannedDate = (data['planned_date'] as Timestamp?)?.toDate();
            final status      = (data['appointment_status'] as String?) ?? 'upcoming';
            return _AppointmentRow(
              date:   _formatDateAr(plannedDate),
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
    final Color color;
    final String label;
    final IconData icon;

    switch (status.toLowerCase()) {
      case 'completed':
      case 'done':
        color = kSuccess; label = 'مكتمل'; icon = Icons.check_circle_outline_rounded;
        break;
      case 'cancelled':
        color = kError; label = 'ملغى'; icon = Icons.cancel_outlined;
        break;
      case 'overdue':
        color = kError; label = 'متأخر'; icon = Icons.error_outline_rounded;
        break;
      case 'postponed':
        color = kWarning; label = 'مؤجل'; icon = Icons.update_rounded;
        break;
      default:
        color = kPrimaryBlue; label = 'قادم'; icon = Icons.event_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x10000000), blurRadius: 10, offset: Offset(0, 4)),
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
              const Text(
                'تاريخ الموعد',
                style: TextStyle(color: kSecondaryText, fontSize: 12),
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
