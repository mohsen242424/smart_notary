import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kSelectedChildPath = 'manaa_selected_child_path';

final selectedChildProvider =
    NotifierProvider<SelectedChildNotifier, DocumentReference<Map<String, dynamic>>?>(
  SelectedChildNotifier.new,
);

class SelectedChildNotifier extends Notifier<DocumentReference<Map<String, dynamic>>?> {
  var _restoreScheduled = false;

  @override
  DocumentReference<Map<String, dynamic>>? build() {
    if (!_restoreScheduled) {
      _restoreScheduled = true;
      Future.microtask(_restoreFromPrefs);
    }
    return null;
  }

  Future<void> _restoreFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_kSelectedChildPath);
    if (path == null || path.isEmpty) return;
    try {
      final docRef = FirebaseFirestore.instance.doc(path);
      final snap = await docRef.get();
      if (snap.exists) {
        state = docRef;
      } else {
        await prefs.remove(_kSelectedChildPath);
      }
    } catch (_) {
      await prefs.remove(_kSelectedChildPath);
    }
  }

  Future<void> select(DocumentReference<Map<String, dynamic>> childRef) async {
    state = childRef;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSelectedChildPath, childRef.path);
  }

  Future<void> clear() async {
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSelectedChildPath);
  }
}
