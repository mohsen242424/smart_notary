import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  AuthService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _collectionName = 'main-user';
  static const String _prefsKeyNationalId = 'auth.national_id';

  final FirebaseFirestore _firestore;

  Future<String?> getSignedInNationalId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsKeyNationalId);
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKeyNationalId);
  }

  Future<void> signUp({
    required String nationalId,
    required String password,
    String? displayName,
    String? phoneNumber,
    String? email,
  }) async {
    final normalizedId = _normalizeNationalId(nationalId);
    if (normalizedId.isEmpty) {
      throw const AuthException('الرجاء إدخال الرقم الوطني');
    }
    if (password.length < 6) {
      throw const AuthException('كلمة المرور يجب أن تكون 6 أحرف أو أكثر');
    }

    final userRef = _firestore.collection(_collectionName).doc(normalizedId);
    final existing = await userRef.get();
    if (existing.exists) {
      throw const AuthException('هذا الرقم الوطني مسجل مسبقاً');
    }

    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    await userRef.set({
      'uid': normalizedId,
      'national_id': normalizedId,
      'display_name': (displayName ?? '').trim(),
      'name': (displayName ?? '').trim(),
      'phone_number': (phoneNumber ?? '').trim(),
      'email': (email ?? '').trim(),
      'user_rol': 'user',
      'photo_url': '',
      'related_children': <String>[],
      'created_time': FieldValue.serverTimestamp(),
      // extra fields for auth
      'password_salt': salt,
      'password_hash': passwordHash,
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyNationalId, normalizedId);
  }

  Future<void> signIn({
    required String nationalId,
    required String password,
  }) async {
    final normalizedId = _normalizeNationalId(nationalId);
    if (normalizedId.isEmpty) {
      throw const AuthException('الرجاء إدخال الرقم الوطني');
    }

    final userRef = _firestore.collection(_collectionName).doc(normalizedId);
    final snap = await userRef.get();
    if (!snap.exists) {
      throw const AuthException('الرقم الوطني غير مسجل');
    }

    final data = snap.data();
    if (data == null) {
      throw const AuthException('بيانات المستخدم غير متوفرة');
    }

    final salt = (data['password_salt'] as String?) ?? '';
    final expectedHash = (data['password_hash'] as String?) ?? '';
    if (salt.isEmpty || expectedHash.isEmpty) {
      throw const AuthException('حساب غير مهيأ لتسجيل الدخول بكلمة مرور');
    }

    final actualHash = _hashPassword(password, salt);
    if (!_constantTimeEquals(actualHash, expectedHash)) {
      throw const AuthException('كلمة المرور غير صحيحة');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyNationalId, normalizedId);
  }

  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final id = await getSignedInNationalId();
    if (id == null || id.isEmpty) return null;

    final snap = await _firestore.collection(_collectionName).doc(id).get();
    return snap.data();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 6) {
      throw const AuthException('كلمة المرور الجديدة يجب أن تكون 6 أحرف أو أكثر');
    }
    final nationalId = await getSignedInNationalId();
    if (nationalId == null || nationalId.isEmpty) {
      throw const AuthException('لا يوجد مستخدم مسجل حالياً');
    }

    final userRef = _firestore.collection(_collectionName).doc(nationalId);
    final snap = await userRef.get();
    if (!snap.exists || snap.data() == null) {
      throw const AuthException('تعذر تحميل بيانات الحساب');
    }
    final data = snap.data()!;
    final oldSalt = (data['password_salt'] as String?) ?? '';
    final oldHash = (data['password_hash'] as String?) ?? '';
    if (oldSalt.isEmpty || oldHash.isEmpty) {
      throw const AuthException('الحساب غير مهيأ لتغيير كلمة المرور');
    }

    final actualHash = _hashPassword(currentPassword, oldSalt);
    if (!_constantTimeEquals(actualHash, oldHash)) {
      throw const AuthException('كلمة المرور الحالية غير صحيحة');
    }

    final newSalt = _generateSalt();
    final newHash = _hashPassword(newPassword, newSalt);
    await userRef.update({
      'password_salt': newSalt,
      'password_hash': newHash,
    });
  }

  static String _normalizeNationalId(String input) {
    final trimmed = input.trim();
    return trimmed.replaceAll(RegExp(r'\s+'), '');
  }

  static String _generateSalt() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

