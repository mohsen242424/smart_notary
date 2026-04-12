import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  AuthService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  static const String _collectionName = 'main-user';
  static const String _prefsKeyNationalId = 'auth.national_id';
  static const String _manaaDomain = '@manaa.jo';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  /// يحوّل الرقم الوطني إلى بريد اعتباري لـ Firebase Auth: `{id}@manaa.jo`.
  static String manaaEmailFromNationalId(String raw) {
    final id = _normalizeNationalId(raw);
    return '$id$_manaaDomain'.toLowerCase();
  }

  static String _normalizeNationalId(String input) {
    final trimmed = input.trim();
    return trimmed.replaceAll(RegExp(r'\s+'), '');
  }

  static String? nationalIdFromManaaEmail(String? email) {
    if (email == null || email.isEmpty) return null;
    final trimmed = email.trim();
    final lower = trimmed.toLowerCase();
    if (!lower.endsWith(_manaaDomain)) return null;
    return trimmed.substring(0, trimmed.length - _manaaDomain.length);
  }

  Future<String?> getSignedInNationalId() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_prefsKeyNationalId);
    if (cached != null && cached.isNotEmpty) return cached;
    return nationalIdFromManaaEmail(_firebaseAuth.currentUser?.email);
  }

  Future<void> _cacheNationalId(String nationalId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyNationalId, nationalId);
  }

  /// يجلب مستند `main-user`: أولاً بـ [authUid]، ثم احتياطاً بـ [legacyNationalId].
  Future<Map<String, dynamic>?> fetchMainUserProfile({
    required String authUid,
    required String legacyNationalId,
  }) async {
    final uidSnap = await _firestore.collection(_collectionName).doc(authUid).get();
    if (uidSnap.exists && uidSnap.data() != null) {
      return uidSnap.data();
    }
    final legSnap =
        await _firestore.collection(_collectionName).doc(legacyNationalId).get();
    if (legSnap.exists && legSnap.data() != null) {
      return legSnap.data();
    }
    return null;
  }

  void _throwAuthFromFirebase(FirebaseAuthException e) {
    final code = e.code;
    if (code == 'user-not-found' ||
        code == 'wrong-password' ||
        code == 'invalid-credential') {
      throw const AuthException(
        'البريد المعتمد على الرقم الوطني أو كلمة المرور غير صحيحة',
      );
    }
    if (code == 'invalid-email') {
      throw const AuthException('الرقم الوطني غير صالح بعد التحويل إلى بريد');
    }
    if (code == 'user-disabled') {
      throw const AuthException('تم تعطيل هذا الحساب');
    }
    if (code == 'network-request-failed') {
      throw const AuthException('تحقق من الاتصال بالإنترنت');
    }
    if (code == 'too-many-requests') {
      throw const AuthException('محاولات كثيرة، حاول لاحقاً');
    }
    if (code == 'email-already-in-use') {
      throw const AuthException('هذا الرقم الوطني (البريد) مسجل مسبقاً');
    }
    if (code == 'weak-password') {
      throw const AuthException('كلمة المرور ضعيفة');
    }
    throw AuthException('تعذر تسجيل الدخول، حاول مرة أخرى (${e.code})');
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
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

    final manaaEmail = manaaEmailFromNationalId(normalizedId);
    final legacyRef = _firestore.collection(_collectionName).doc(normalizedId);
    final legacyExists = await legacyRef.get();
    if (legacyExists.exists) {
      throw const AuthException('هذا الرقم الوطني مسجل مسبقاً');
    }

    try {
      final cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: manaaEmail,
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid == null || uid.isEmpty) {
        throw const AuthException('تعذر إنشاء الحساب');
      }

      await _firestore.collection(_collectionName).doc(uid).set({
        'uid': uid,
        'national_id': normalizedId,
        'display_name': (displayName ?? '').trim(),
        'name': (displayName ?? '').trim(),
        'phone_number': (phoneNumber ?? '').trim(),
        'email': (email ?? '').trim().isNotEmpty ? email!.trim() : manaaEmail,
        'user_rol': 'user',
        'photo_url': '',
        'related_children': <String>[],
        'created_time': FieldValue.serverTimestamp(),
      });

      await _cacheNationalId(normalizedId);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw const AuthException('هذا الرقم الوطني مسجل مسبقاً');
      }
      _throwAuthFromFirebase(e);
    }
  }

  Future<void> signIn({
    required String nationalId,
    required String password,
  }) async {
    final normalizedId = _normalizeNationalId(nationalId);
    if (normalizedId.isEmpty) {
      throw const AuthException('الرجاء إدخال الرقم الوطني');
    }

    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: manaaEmailFromNationalId(normalizedId),
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid == null || uid.isEmpty) {
        await _firebaseAuth.signOut();
        throw const AuthException('تعذر إكمال تسجيل الدخول');
      }

      final data = await fetchMainUserProfile(
        authUid: uid,
        legacyNationalId: normalizedId,
      );
      if (data == null) {
        await _firebaseAuth.signOut();
        throw const AuthException(
          'لا يوجد ملف مستخدم مرتبط بهذا الحساب في قاعدة البيانات',
        );
      }

      final nid = (data['national_id'] as String?)?.trim();
      await _cacheNationalId((nid != null && nid.isNotEmpty) ? nid : normalizedId);
    } on FirebaseAuthException catch (e) {
      _throwAuthFromFirebase(e);
    }
  }

  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    final legacyId =
        await getSignedInNationalId() ?? nationalIdFromManaaEmail(user.email);
    if (legacyId == null || legacyId.isEmpty) return null;

    return fetchMainUserProfile(authUid: user.uid, legacyNationalId: legacyId);
  }

  /// يحدّث حقل `phone_number` في مستند `main-user/{uid}` للمستخدم الحالي.
  Future<void> updateProfilePhoneNumber(String raw) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthException('لا يوجد مستخدم مسجل حالياً');
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const AuthException('أدخل رقم الهاتف');
    }
    final digits = trimmed.replaceAll(RegExp(r'\s+'), '');
    if (digits.replaceAll(RegExp(r'\D'), '').length < 9) {
      throw const AuthException('رقم الهاتف قصير جداً');
    }
    try {
      final ref = _firestore.collection(_collectionName).doc(user.uid);
      final snap = await ref.get();
      if (!snap.exists) {
        throw const AuthException('تعذر العثور على ملف المستخدم');
      }
      await ref.update({'phone_number': trimmed});
    } on FirebaseException catch (e) {
      throw AuthException('تعذر حفظ الرقم (${e.code})');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 6) {
      throw const AuthException('كلمة المرور الجديدة يجب أن تكون 6 أحرف أو أكثر');
    }
    final user = _firebaseAuth.currentUser;
    if (user == null || user.email == null || user.email!.isEmpty) {
      throw const AuthException('لا يوجد مستخدم مسجل حالياً');
    }

    try {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      final code = e.code;
      if (code == 'wrong-password' || code == 'invalid-credential') {
        throw const AuthException('كلمة المرور الحالية غير صحيحة');
      }
      if (code == 'requires-recent-login') {
        throw const AuthException('انتهت صلاحية الجلسة، سجّل الدخول مجدداً ثم أعد المحاولة');
      }
      if (code == 'network-request-failed') {
        throw const AuthException('تحقق من الاتصال بالإنترنت');
      }
      throw AuthException('تعذر تغيير كلمة المرور، حاول مرة أخرى (${e.code})');
    }
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
