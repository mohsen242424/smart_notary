import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/appointment.dart';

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

DateTime _scheduleDueDate(DateTime birthDate, int targetMonth) {
  final rawM = birthDate.month + targetMonth;
  return DateTime(
    birthDate.year + (rawM - 1) ~/ 12,
    (rawM - 1) % 12 + 1,
    birthDate.day,
  );
}

String? _extractVaccineId(dynamic field) {
  if (field is DocumentReference) return field.id;
  if (field is String && field.isNotEmpty) return field;
  return null;
}

/// If [childRef] has **zero** appointment documents (for `child/{id}` as `child_id` reference),
/// creates one per `vaccines_master` row using the `appointments` field set only.
///
/// Uses deterministic doc ids `{childId}_{vaccineId}` with [SetOptions.merge] to avoid clobbering
/// CMS edits when re-run.
Future<void> ensureAppointmentsSeededForChild(
  DocumentReference<Map<String, dynamic>> childRef,
) async {
  final fs = FirebaseFirestore.instance;
  final ffChild = appointmentChildRefForFlutterFlow(childRef);

  final existing = await fs
      .collection('appointments')
      .where(AppointmentFields.childId, isEqualTo: ffChild)
      .limit(1)
      .get();
  if (existing.docs.isNotEmpty) return;

  final childSnap = await childRef.get();
  final birth = _readBirthDate(childSnap.data());
  if (birth == null) return;

  final vacSnap = await fs.collection('vaccines_master').get();
  if (vacSnap.docs.isEmpty) return;

  final histSnap = await fs
      .collection('vaccination_history')
      .where('child_id', isEqualTo: childRef)
      .get();
  final takenVaccineIds = <String>{};
  for (final h in histSnap.docs) {
    final id = _extractVaccineId(h.data()['vaccine_id']);
    if (id != null) takenVaccineIds.add(id);
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  // ignore: avoid_print
  print('DEBUG: Starting Auto-seeding for child: ${childRef.id}');

  var batch = fs.batch();
  var ops = 0;
  const maxBatch = 450;

  for (final vDoc in vacSnap.docs) {
    final vd = vDoc.data();
    final targetMonth = (vd['target_month'] as num?)?.toInt() ?? 0;
    final planned = _scheduleDueDate(birth, targetMonth);
    final plannedDay = DateTime(planned.year, planned.month, planned.day);

    final String status;
    if (takenVaccineIds.contains(vDoc.id)) {
      status = 'completed';
    } else if (plannedDay.isBefore(today)) {
      status = 'missed';
    } else {
      status = 'scheduled';
    }

    final docId = '${childRef.id}_${vDoc.id}';
    final apptRef = fs.collection('appointments').doc(docId);
    final vaccineRef = appointmentVaccineRef(vDoc.id);
    final payload = Appointment(
      childRef: ffChild,
      vaccineRef: vaccineRef,
      plannedDate: Timestamp.fromDate(plannedDay),
      appointmentStatus: status,
    ).toFirestore();

    batch.set(apptRef, payload, SetOptions(merge: true));
    ops++;
    if (ops >= maxBatch) {
      await batch.commit();
      batch = fs.batch();
      ops = 0;
    }
  }
  if (ops > 0) {
    await batch.commit();
  }
}
