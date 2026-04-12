import 'package:cloud_firestore/cloud_firestore.dart';

/// Firebase child collection for `child_id` on `appointments` (singular `child`).
const String kAppointmentChildCollection = 'child';
const String kAppointmentVaccineCollection = 'vaccines_master';

/// FlutterFlow `appointments` schema field names (Manage Content).
abstract final class AppointmentFields {
  static const childId = 'child_id';
  static const vaccineId = 'vaccine_id';
  static const plannedDate = 'planned_date';
  static const lastReminderDate = 'last_reminder_date';
  static const appointmentStatus = 'appointment_status';
}

/// Resolves any child document id to `child/{id}` for appointment queries & writes.
DocumentReference<Map<String, dynamic>> appointmentChildRefForFlutterFlow(
  DocumentReference appChildRef,
) {
  return FirebaseFirestore.instance
      .collection(kAppointmentChildCollection)
      .doc(appChildRef.id);
}

/// `vaccines_master/{id}` reference (FlutterFlow schema).
DocumentReference<Map<String, dynamic>> appointmentVaccineRef(String vaccineDocId) {
  return FirebaseFirestore.instance
      .collection(kAppointmentVaccineCollection)
      .doc(vaccineDocId);
}

DocumentReference<Map<String, dynamic>>? _parseChildRef(dynamic raw) {
  if (raw is DocumentReference) {
    return appointmentChildRefForFlutterFlow(raw);
  }
  if (raw is String && raw.isNotEmpty) {
    if (raw.contains('/')) {
      return appointmentChildRefForFlutterFlow(
        FirebaseFirestore.instance.doc(raw),
      );
    }
    return FirebaseFirestore.instance.collection(kAppointmentChildCollection).doc(raw);
  }
  return null;
}

DocumentReference<Map<String, dynamic>>? _parseVaccineRef(dynamic raw) {
  if (raw is DocumentReference) {
    return appointmentVaccineRef(raw.id);
  }
  if (raw is String && raw.isNotEmpty) {
    if (raw.contains('/')) {
      return appointmentVaccineRef(raw.split('/').last);
    }
    return appointmentVaccineRef(raw);
  }
  return null;
}

Timestamp? _parseTimestamp(dynamic raw) {
  if (raw is Timestamp) return raw;
  if (raw is DateTime) return Timestamp.fromDate(raw);
  return null;
}

Timestamp _parsePlannedDate(dynamic raw) {
  final ts = _parseTimestamp(raw);
  if (ts != null) return ts;
  return Timestamp.fromDate(DateTime.now());
}

Timestamp? _parseLastReminder(dynamic raw) {
  return _parseTimestamp(raw);
}

/// Appointment document aligned with FlutterFlow schema:
/// [AppointmentFields] only (`DocumentReference` + `Timestamp` + `String`).
class Appointment {
  const Appointment({
    required this.childRef,
    required this.vaccineRef,
    required this.plannedDate,
    required this.appointmentStatus,
    this.lastReminderDate,
  });

  final DocumentReference<Map<String, dynamic>> childRef;
  final DocumentReference<Map<String, dynamic>> vaccineRef;
  final Timestamp plannedDate;
  final String appointmentStatus;
  final Timestamp? lastReminderDate;

  /// Returns null if `child_id` / `vaccine_id` cannot be parsed as references.
  static Appointment? fromFirestore(DocumentSnapshot<Map<String, dynamic>> snap) {
    final d = snap.data();
    if (d == null) return null;
    final child = _parseChildRef(d[AppointmentFields.childId]);
    final vaccine = _parseVaccineRef(d[AppointmentFields.vaccineId]);
    if (child == null || vaccine == null) return null;
    return Appointment(
      childRef: child,
      vaccineRef: vaccine,
      plannedDate: _parsePlannedDate(d[AppointmentFields.plannedDate]),
      appointmentStatus:
          (d[AppointmentFields.appointmentStatus] as String?)?.trim().isNotEmpty == true
              ? d[AppointmentFields.appointmentStatus] as String
              : 'upcoming',
      lastReminderDate: _parseLastReminder(d[AppointmentFields.lastReminderDate]),
    );
  }

  /// Payload for [DocumentReference.set] / batch writes (FlutterFlow field set only).
  Map<String, dynamic> toFirestore() {
    return {
      AppointmentFields.childId: childRef,
      AppointmentFields.vaccineId: vaccineRef,
      AppointmentFields.plannedDate: plannedDate,
      AppointmentFields.appointmentStatus: appointmentStatus,
      if (lastReminderDate != null) AppointmentFields.lastReminderDate: lastReminderDate,
    };
  }
}
