import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/brand_colors.dart';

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
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(
        backgroundColor: kPrimaryBackground,
        elevation: 0,
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: widget.childRef.snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data();
            final childName =
                (data?['child_name'] as String?)?.trim().isNotEmpty == true
                    ? (data?['child_name'] as String).trim()
                    : widget.fallbackChildName;
            final nationalId =
                (data?['national_id'] as String?)?.trim().isNotEmpty == true
                    ? (data?['national_id'] as String).trim()
                    : widget.fallbackNationalId;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  childName,
                  style: const TextStyle(color: kPrimaryText),
                ),
                const SizedBox(height: 2),
                Text(
                  nationalId,
                  style: const TextStyle(
                    color: kSecondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            );
          },
        ),
        iconTheme: const IconThemeData(color: kPrimaryText),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: TabBar(
              controller: _controller,
              labelColor: Colors.white,
              unselectedLabelColor: kSecondaryText,
              indicator: BoxDecoration(
                color: kPrimaryBlue,
                borderRadius: BorderRadius.circular(28),
              ),
              tabs: const [
                Tab(text: 'التطعيمات'),
                Tab(text: 'الشهادات'),
                Tab(text: 'المواعيد'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _controller,
        children: [
          _VaccinesSection(
            childRef: widget.childRef,
          ),
          _CertificatesSection(childRef: widget.childRef),
          _AppointmentsSection(childRef: widget.childRef),
        ],
      ),
    );
  }
}

class _VaccinesSection extends StatelessWidget {
  const _VaccinesSection({required this.childRef});

  final DocumentReference<Map<String, dynamic>> childRef;

  @override
  Widget build(BuildContext context) {
    final historyQuery = FirebaseFirestore.instance
        .collection('vaccination_history')
        .where('child_id', isEqualTo: childRef);
    final appointmentsQuery = FirebaseFirestore.instance
        .collection('appointments')
        .where('child_id', isEqualTo: childRef);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: historyQuery.snapshots(),
      builder: (context, historySnapshot) {
        if (historySnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (historySnapshot.hasError) {
          return const Center(child: Text('حدث خطأ أثناء تحميل المطاعيم'));
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: appointmentsQuery.snapshots(),
          builder: (context, appointmentSnapshot) {
            if (appointmentSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (appointmentSnapshot.hasError) {
              return const Center(child: Text('حدث خطأ أثناء تحميل المواعيد'));
            }

            final historyDocs = historySnapshot.data?.docs ?? [];
            final appointmentDocs = appointmentSnapshot.data?.docs ?? [];

            final vaccineIds = <String>{};
            for (final doc in historyDocs) {
              final id = _extractVaccineId(doc.data()['vaccine_id']);
              if (id != null) vaccineIds.add(id);
            }
            for (final doc in appointmentDocs) {
              final id = _extractVaccineId(doc.data()['vaccine_id']);
              if (id != null) vaccineIds.add(id);
            }

            return FutureBuilder<Map<String, String>>(
              future: _fetchVaccineNames(vaccineIds),
              builder: (context, namesSnapshot) {
                if (namesSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final vaccineNames = namesSnapshot.data ?? {};
                final items = _buildItems(
                  historyDocs: historyDocs,
                  appointmentDocs: appointmentDocs,
                  vaccineNames: vaccineNames,
                );

                if (items.isEmpty) {
                  return const Center(
                    child: Text('لا توجد مطاعيم مسجلة لهذا الطفل'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  itemCount: items.length,
                  separatorBuilder: (_, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _VaccineDataCard(item: items[index]),
                );
              },
            );
          },
        );
      },
    );
  }
  String? _extractVaccineId(dynamic vaccineField) {
    if (vaccineField is DocumentReference<Map<String, dynamic>>) {
      return vaccineField.id;
    }
    if (vaccineField is DocumentReference) {
      return vaccineField.id;
    }
    if (vaccineField is String && vaccineField.isNotEmpty) {
      return vaccineField;
    }
    return null;
  }

  Future<Map<String, String>> _fetchVaccineNames(Set<String> vaccineIds) async {
    final result = <String, String>{};
    if (vaccineIds.isEmpty) return result;
    final master = FirebaseFirestore.instance.collection('vaccines_master');
    for (final id in vaccineIds) {
      final doc = await master.doc(id).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          result[id] = (data['vaccine_name'] as String?) ?? id;
        }
      } else {
        result[id] = id;
      }
    }
    return result;
  }

  List<_VaccineUiItem> _buildItems({
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> historyDocs,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> appointmentDocs,
    required Map<String, String> vaccineNames,
  }) {
    final items = <_VaccineUiItem>[];

    for (final doc in historyDocs) {
      final data = doc.data();
      final vaccineId = _extractVaccineId(data['vaccine_id']) ?? '';
      final statusRaw = ((data['status'] as String?) ?? '').toLowerCase().trim();
      final dateGiven = data['date_given'] as Timestamp?;
      final label = vaccineNames[vaccineId] ?? vaccineId;

      items.add(
        _VaccineUiItem(
          vaccineName: label.isEmpty ? 'مطعوم' : label,
          status: statusRaw.isEmpty ? 'taken' : statusRaw,
          dateLabel: dateGiven?.toDate().toString(),
          appointmentDocId: null,
          plannedDate: null,
        ),
      );
    }

    for (final doc in appointmentDocs) {
      final data = doc.data();
      final vaccineId = _extractVaccineId(data['vaccine_id']) ?? '';
      final appointmentStatus =
          ((data['appointment_status'] as String?) ?? 'upcoming').toLowerCase().trim();
      final planned = data['planned_date'] as Timestamp?;
      final label = vaccineNames[vaccineId] ?? vaccineId;
      final normalizedName = label.isEmpty ? 'مطعوم' : label;

      final alreadyInHistory = items.any((e) => e.vaccineName == normalizedName);
      if (alreadyInHistory) continue;

      items.add(
        _VaccineUiItem(
          vaccineName: normalizedName,
          status: appointmentStatus,
          dateLabel: null,
          appointmentDocId: doc.id,
          plannedDate: planned,
        ),
      );
    }

    return items;
  }
}

class _VaccineUiItem {
  const _VaccineUiItem({
    required this.vaccineName,
    required this.status,
    required this.dateLabel,
    required this.appointmentDocId,
    required this.plannedDate,
  });

  final String vaccineName;
  final String status;
  final String? dateLabel;
  final String? appointmentDocId;
  final Timestamp? plannedDate;
}

class _VaccineDataCard extends StatelessWidget {
  const _VaccineDataCard({required this.item});

  final _VaccineUiItem item;

  bool get _isCompleted => item.status == 'taken' || item.status == 'completed';
  bool get _isOverdue => item.status == 'overdue';

  @override
  Widget build(BuildContext context) {
    final statusColor = _isCompleted
        ? kSuccess
        : _isOverdue
            ? kError
            : kWarning;
    final statusText = _isCompleted
        ? 'مأخوذ'
        : _isOverdue
            ? 'متأخر'
            : 'قادم';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.vaccineName,
                  style: const TextStyle(
                    color: kPrimaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                statusText,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isCompleted)
            Text(
              'التاريخ: ${item.dateLabel ?? '-'}',
              style: const TextStyle(color: kSecondaryText),
            )
          else
            Text(
              'موعد مبدئي: ${item.plannedDate?.toDate().toString() ?? '-'}',
              style: const TextStyle(color: kSecondaryText),
            ),
          const SizedBox(height: 10),
          if (_isCompleted)
            const SizedBox.shrink()
          else if (_isOverdue)
            SizedBox(
              height: 44,
              child: OutlinedButton(
                onPressed: () async {
                  if (item.appointmentDocId == null) return;
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(item.appointmentDocId)
                      .update({
                    'last_reminder_date': FieldValue.serverTimestamp(),
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: kError,
                  side: const BorderSide(color: kError),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('بلاغ'),
              ),
            )
          else
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: () async {
                  if (item.appointmentDocId == null) return;
                  final nextDate = (item.plannedDate?.toDate() ?? DateTime.now())
                      .add(const Duration(days: 7));
                  await FirebaseFirestore.instance
                      .collection('appointments')
                      .doc(item.appointmentDocId)
                      .update({
                    'planned_date': Timestamp.fromDate(nextDate),
                    'appointment_status': 'postponed',
                    'last_reminder_date': FieldValue.serverTimestamp(),
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text('تأجيل'),
              ),
            ),
        ],
      ),
    );
  }
}

class _CertificatesSection extends StatelessWidget {
  const _CertificatesSection({required this.childRef});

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
        final doc = snapshot.data?.docs.isNotEmpty == true
            ? snapshot.data!.docs.first
            : null;
        final data = doc?.data();
        final qrData = (data?['qr_code_data'] as String?)?.trim();
        final verifyStatus = (data?['status'] as String?)?.trim();

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.qr_code_2,
                      size: 140,
                      color: kPrimaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  qrData?.isNotEmpty == true ? qrData! : 'لا يوجد رمز QR',
                  style: const TextStyle(
                    color: kSecondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'حالة التحقق: ${verifyStatus?.isNotEmpty == true ? verifyStatus : 'غير متوفر'}',
                  style: const TextStyle(color: kSecondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AppointmentsSection extends StatelessWidget {
  const _AppointmentsSection({required this.childRef});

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
          return const Center(child: Text('لا توجد مواعيد حالياً'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          separatorBuilder: (_, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final plannedDate = data['planned_date'] as Timestamp?;
            final status = (data['appointment_status'] as String?) ?? 'upcoming';
            return _AppointmentRow(
              date: plannedDate?.toDate().toString() ?? 'غير محدد',
              clinic: 'الحالة: $status',
            );
          },
        );
      },
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({required this.date, required this.clinic});

  final String date;
  final String clinic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_note_outlined, color: kPrimaryBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  date,
                  style: const TextStyle(color: kPrimaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  clinic,
                  style: const TextStyle(color: kSecondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

