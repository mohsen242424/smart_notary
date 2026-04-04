import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../auth/auth_service.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';

/// موعد مخزّن مع مرجع المستند لعرضه في القائمة.
class _AppointmentEntry {
  const _AppointmentEntry({required this.doc, required this.day});

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final DateTime day;
}

DateTime _dateOnlyLocal(DateTime d) => DateTime(d.year, d.month, d.day);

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

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedDay = _dateOnlyLocal(now);
    _selectedDay = _focusedDay;
  }

  Map<DateTime, int> _eventCountsFromDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final map = <DateTime, int>{};
    for (final doc in docs) {
      final planned = (doc.data()['planned_date'] as Timestamp?)?.toDate();
      if (planned == null) continue;
      final key = _dateOnlyLocal(planned);
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  List<_AppointmentEntry> _entriesForDay(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    DateTime day,
  ) {
    final target = _dateOnlyLocal(day);
    final out = <_AppointmentEntry>[];
    for (final doc in docs) {
      final planned = (doc.data()['planned_date'] as Timestamp?)?.toDate();
      if (planned == null) continue;
      if (_dateOnlyLocal(planned) == target) {
        out.add(_AppointmentEntry(doc: doc, day: target));
      }
    }
    out.sort((a, b) {
      final ta = (a.doc.data()['planned_date'] as Timestamp?)?.toDate();
      final tb = (b.doc.data()['planned_date'] as Timestamp?)?.toDate();
      if (ta == null && tb == null) return 0;
      if (ta == null) return 1;
      if (tb == null) return -1;
      return ta.compareTo(tb);
    });
    return out;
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
          initialDate: _selectedDay,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isSmall = width < 380;
    final calFontSize = isSmall ? 13.0 : 14.0;

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(title: const Text('المواعيد')),
      floatingActionButton: FutureBuilder<Map<String, dynamic>?>(
        future: AuthService().getCurrentUserProfile(),
        builder: (context, profileSnap) {
          final refs = _extractChildRefs(profileSnap.data ?? {});
          if (refs.isEmpty) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () => _openBookSheet(childRefs: refs),
            icon: const Icon(Icons.add_rounded),
            label: const Text('حجز موعد'),
          );
        },
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: AuthService().getCurrentUserProfile(),
        builder: (context, profileSnapshot) {
          final profile = profileSnapshot.data ?? {};
          final refs = _extractChildRefs(profile);
          if (refs.isEmpty) {
            return const Center(child: Text('لا يوجد أطفال مرتبطون بالحساب'));
          }

          final queryRefs = refs.length > 10 ? refs.sublist(0, 10) : refs;

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('appointments')
                .where('child_id', whereIn: queryRefs)
                .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data?.docs ?? [];
              docs.sort((a, b) {
                final da = (a.data()['planned_date'] as Timestamp?)?.toDate();
                final db = (b.data()['planned_date'] as Timestamp?)?.toDate();
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return da.compareTo(db);
              });

              final eventCounts = _eventCountsFromDocs(docs);
              final dayEntries = _entriesForDay(docs, _selectedDay);

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  if (refs.length > 10)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppHintBanner(
                        message:
                            'يُعرض حالياً مواعيد أول 10 أطفال مرتبطين بالحساب (حد Firestore).',
                        error: false,
                      ),
                    ),
                  AppCardBox(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                    child: TableCalendar<Object>(
                      firstDay: DateTime(2020, 1, 1),
                      lastDay: DateTime(2035, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
                      calendarFormat: _calendarFormat,
                      locale: 'ar',
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'شهر',
                        CalendarFormat.twoWeeks: 'أسبوعان',
                        CalendarFormat.week: 'أسبوع',
                      },
                      startingDayOfWeek: StartingDayOfWeek.saturday,
                      eventLoader: (day) {
                        final n = eventCounts[_dateOnlyLocal(day)] ?? 0;
                        if (n <= 0) return const [];
                        return List<Object>.generate(n, (_) => Object());
                      },
                      onDaySelected: (selected, focused) {
                        setState(() {
                          _selectedDay = _dateOnlyLocal(selected);
                          _focusedDay = _dateOnlyLocal(focused);
                        });
                      },
                      onFormatChanged: (f) => setState(() => _calendarFormat = f),
                      onPageChanged: (focused) {
                        _focusedDay = _dateOnlyLocal(focused);
                      },
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        weekendTextStyle: TextStyle(
                          color: kPrimaryText,
                          fontSize: calFontSize,
                        ),
                        defaultTextStyle: TextStyle(
                          color: kPrimaryText,
                          fontSize: calFontSize,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: kPrimaryBlue,
                          shape: BoxShape.circle,
                        ),
                        selectedTextStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        todayDecoration: BoxDecoration(
                          color: kPrimaryBlue.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: TextStyle(
                          color: kPrimaryText,
                          fontWeight: FontWeight.w800,
                          fontSize: calFontSize,
                        ),
                        markersMaxCount: 3,
                        markerDecoration: const BoxDecoration(
                          color: kAccentPink,
                          shape: BoxShape.circle,
                        ),
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: kSecondaryText, fontSize: calFontSize - 1),
                        weekendStyle: TextStyle(color: kSecondaryText, fontSize: calFontSize - 1),
                      ),
                      headerStyle: HeaderStyle(
                        formatButtonVisible: true,
                        titleCentered: true,
                        titleTextStyle: TextStyle(
                          color: kPrimaryText,
                          fontSize: isSmall ? 15 : 17,
                          fontWeight: FontWeight.w700,
                        ),
                        leftChevronIcon: Icon(Icons.chevron_left_rounded, color: kPrimaryBlue, size: isSmall ? 26 : 30),
                        rightChevronIcon: Icon(Icons.chevron_right_rounded, color: kPrimaryBlue, size: isSmall ? 26 : 30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'مواعيد ${_selectedDay.year}/${_selectedDay.month}/${_selectedDay.day}',
                    style: TextStyle(
                      color: kPrimaryText,
                      fontSize: isSmall ? 15 : 16,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 8),
                  if (dayEntries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'لا توجد مواعيد في هذا اليوم',
                        style: TextStyle(color: kSecondaryText, fontSize: isSmall ? 14 : 15),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ...dayEntries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AppointmentTile(doc: e.doc),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({required this.doc});
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  @override
  Widget build(BuildContext context) {
    final data = doc.data();
    final planned = (data['planned_date'] as Timestamp?)?.toDate();
    final dateLabel = planned == null
        ? 'غير محدد'
        : '${planned.year}-${planned.month.toString().padLeft(2, '0')}-${planned.day.toString().padLeft(2, '0')}';
    final status = (data['appointment_status'] as String?) ?? 'upcoming';
    final vaccineField = data['vaccine_id'];
    final childField = data['child_id'];

    return AppCardBox(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const Icon(Icons.event_note_outlined, color: kPrimaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FutureBuilder<String>(
                  future: _resolveVaccineName(vaccineField),
                  builder: (context, snap) => Text(
                    snap.data ?? 'مطعوم',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 4),
                FutureBuilder<String>(
                  future: _resolveChildLabel(childField),
                  builder: (context, snap) => Text(
                    'الطفل: ${snap.data ?? '—'}',
                    style: const TextStyle(color: kSecondaryText, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 4),
                Text('$dateLabel — الحالة: $status'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<String> _resolveVaccineName(dynamic vaccineField) async {
    if (vaccineField is DocumentReference<Map<String, dynamic>>) {
      final d = await vaccineField.get();
      return (d.data()?['vaccine_name'] as String?) ?? 'مطعوم';
    }
    if (vaccineField is DocumentReference) {
      final d = await FirebaseFirestore.instance.doc(vaccineField.path).get();
      return (d.data()?['vaccine_name'] as String?) ?? 'مطعوم';
    }
    if (vaccineField is String && vaccineField.isNotEmpty) {
      final d =
          await FirebaseFirestore.instance.collection('vaccines_master').doc(vaccineField).get();
      return (d.data()?['vaccine_name'] as String?) ?? 'مطعوم';
    }
    return 'مطعوم';
  }

  Future<String> _resolveChildLabel(dynamic childField) async {
    if (childField is DocumentReference<Map<String, dynamic>>) {
      final d = await childField.get();
      final data = d.data();
      final name = (data?['child_name'] as String?)?.trim();
      if (name != null && name.isNotEmpty) return name;
      final id = (data?['national_id'] as String?)?.trim();
      if (id != null && id.isNotEmpty) return id;
      return childField.id;
    }
    if (childField is DocumentReference) {
      final d = await FirebaseFirestore.instance.doc(childField.path).get();
      final data = d.data();
      final name = (data?['child_name'] as String?)?.trim();
      if (name != null && name.isNotEmpty) return name;
      return childField.id;
    }
    return '—';
  }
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
    _vaccinesFuture =
        FirebaseFirestore.instance.collection('vaccines_master').get();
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
      locale: const Locale('ar', 'JO'),
    );
    if (d != null) setState(() => _pickedDate = _dateOnlyLocal(d));
  }

  Future<void> _submit() async {
    final child = _selectedChild;
    final vaccine = _selectedVaccineRef;
    if (child == null || vaccine == null) {
      setState(() => _error = 'يرجى اختيار الطفل والمطعوم.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // بداية اليوم بالتوقيت المحلي (بدون إزاحة UTC) لتطابق ما يختاره المستخدم في التقويم/المنتقي.
      final planned = DateTime(_pickedDate.year, _pickedDate.month, _pickedDate.day);
      await FirebaseFirestore.instance.collection('appointments').add({
        'child_id': child,
        'vaccine_id': vaccine,
        'planned_date': Timestamp.fromDate(planned),
        'appointment_status': 'upcoming',
      });
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'تعذر حفظ الموعد. حاول مجدداً.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                'حجز موعد تطعيم',
                style: TextStyle(
                  fontSize: MediaQuery.sizeOf(context).width < 380 ? 18 : 20,
                  fontWeight: FontWeight.w800,
                  color: kPrimaryText,
                ),
                textAlign: TextAlign.right,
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
                  Text('الطفل', style: TextStyle(color: kSecondaryText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  FutureBuilder<Map<String, String>>(
                    future: _loadChildLabels(widget.childRefs),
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
                                title: Text(label, textAlign: TextAlign.right),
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
                  Text('المطعوم', style: TextStyle(color: kSecondaryText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchVaccine,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: 'بحث باسم المطعوم',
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
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      final q = _searchVaccine.text.trim().toLowerCase();
                      var docs = vSnap.data?.docs ?? [];
                      if (q.isNotEmpty) {
                        docs = docs.where((d) {
                          final name = (d.data()['vaccine_name'] as String?)?.toLowerCase() ?? '';
                          return name.contains(q) || d.id.toLowerCase().contains(q);
                        }).toList();
                      }
                      if (docs.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('لا توجد مطاعيم في القائمة', textAlign: TextAlign.center),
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
                              final name =
                                  (doc.data()['vaccine_name'] as String?)?.trim().isNotEmpty == true
                                      ? (doc.data()['vaccine_name'] as String).trim()
                                      : doc.id;
                              final ref = FirebaseFirestore.instance
                                  .collection('vaccines_master')
                                  .doc(doc.id);
                              final sel = _selectedVaccineRef?.path == ref.path;
                              return ListTile(
                                onTap: () {
                                  setState(() {
                                    _selectedVaccineRef = ref;
                                    _selectedVaccineName = name;
                                  });
                                },
                                title: Text(name, textAlign: TextAlign.right),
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
                  ),
                  const SizedBox(height: 18),
                  Text('التاريخ', style: TextStyle(color: kSecondaryText, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  AppCardBox(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    radius: 18,
                    child: ListTile(
                      title: Text(
                        '${_pickedDate.year}-${_pickedDate.month.toString().padLeft(2, '0')}-${_pickedDate.day.toString().padLeft(2, '0')}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: _selectedVaccineName.isEmpty
                          ? null
                          : Text('المطعوم: $_selectedVaccineName', textAlign: TextAlign.right),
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
                        : const Text('تأكيد الحجز', style: TextStyle(fontWeight: FontWeight.w700)),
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

Future<Map<String, String>> _loadChildLabels(
  List<DocumentReference<Map<String, dynamic>>> refs,
) async {
  final map = <String, String>{};
  for (final ref in refs) {
    final d = await ref.get();
    final data = d.data();
    final name = (data?['child_name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) {
      map[ref.path] = name;
    } else {
      final nid = (data?['national_id'] as String?)?.trim();
      map[ref.path] = (nid != null && nid.isNotEmpty) ? nid : ref.id;
    }
  }
  return map;
}
