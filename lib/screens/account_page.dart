import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';
import 'login_screen.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _auth = AuthService();
  late Future<({Map<String, dynamic>? profile, int linkedChildrenCount})>
      _accountFuture;

  @override
  void initState() {
    super.initState();
    _accountFuture = _loadAccountData();
  }

  void _reloadAccount() {
    setState(() {
      _accountFuture = _loadAccountData();
    });
  }

  Future<({Map<String, dynamic>? profile, int linkedChildrenCount})>
      _loadAccountData() async {
    final profile = await _auth.getCurrentUserProfile();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    var count = 0;
    if (uid != null && uid.isNotEmpty) {
      final snap = await FirebaseFirestore.instance
          .collection('child')
          .where('parent_uid', isEqualTo: uid)
          .get();
      count = snap.docs.length;
    }
    return (profile: profile, linkedChildrenCount: count);
  }

  // ── Actions ─────────────────────────────────────────────────────────────

  Future<void> _logout(BuildContext context) async {
    await _auth.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _openChangePasswordSheet() async {
    final currentCtrl = TextEditingController();
    final newCtrl     = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey     = GlobalKey<FormState>();
    var obscure1 = true, obscure2 = true, obscure3 = true;
    var busy     = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
            20, 20, 20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDE3EC),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kPrimaryBlue.withValues(alpha: 0.12),
                      ),
                      child: const Icon(Icons.lock_reset_rounded, color: kPrimaryBlue, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'تغيير كلمة السر',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kPrimaryText),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (error != null) ...[
                  AppHintBanner(message: error!, error: true),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: currentCtrl,
                  obscureText: obscure1,
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور الحالية',
                    suffixIcon: IconButton(
                      onPressed: () => set(() => obscure1 = !obscure1),
                      icon: Icon(obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'أدخل كلمة المرور الحالية' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: newCtrl,
                  obscureText: obscure2,
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور الجديدة',
                    suffixIcon: IconButton(
                      onPressed: () => set(() => obscure2 = !obscure2),
                      icon: Icon(obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'أدخل كلمة المرور الجديدة';
                    if (v.length < 6) return 'الحد الأدنى 6 أحرف';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: obscure3,
                  decoration: InputDecoration(
                    labelText: 'تأكيد كلمة المرور الجديدة',
                    suffixIcon: IconButton(
                      onPressed: () => set(() => obscure3 = !obscure3),
                      icon: Icon(obscure3 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'أعد تأكيد كلمة المرور';
                    if (v != newCtrl.text) return 'كلمتا المرور غير متطابقتين';
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          set(() { busy = true; error = null; });
                          try {
                            await _auth.changePassword(
                              currentPassword: currentCtrl.text,
                              newPassword: newCtrl.text,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } on AuthException catch (e) {
                            set(() => error = e.message);
                          } catch (_) {
                            set(() => error = 'حدث خطأ أثناء تغيير كلمة السر');
                          } finally {
                            set(() => busy = false);
                          }
                        },
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(busy ? 'جاري الحفظ...' : 'حفظ كلمة المرور'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openEditPhoneSheet(String currentDisplay) async {
    final initial = currentDisplay == 'غير متوفر' ? '' : currentDisplay;
    final controller = TextEditingController(text: initial);
    final formKey = GlobalKey<FormState>();
    var busy = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(
            20, 20, 20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDE3EC),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kPrimaryBlue.withValues(alpha: 0.12),
                      ),
                      child: const Icon(
                        Icons.phone_android_rounded,
                        color: kPrimaryBlue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'تعديل رقم الهاتف',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: kPrimaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (error != null) ...[
                  AppHintBanner(message: error!, error: true),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف',
                    hintText: 'مثال: 0791234567',
                  ),
                  validator: (v) {
                    final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (d.length < 9) {
                      return 'أدخل رقماً صحيحاً (لا يقل عن 9 أرقام)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          set(() {
                            busy = true;
                            error = null;
                          });
                          try {
                            await _auth.updateProfilePhoneNumber(controller.text);
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            _reloadAccount();
                          } on AuthException catch (e) {
                            set(() => error = e.message);
                          } catch (_) {
                            set(() => error = 'تعذر حفظ الرقم');
                          } finally {
                            set(() => busy = false);
                          }
                        },
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(busy ? 'جاري الحفظ...' : 'حفظ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    controller.dispose();
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      body: FutureBuilder<({Map<String, dynamic>? profile, int linkedChildrenCount})>(
        future: _accountFuture,
        builder: (context, snapshot) {
          final payload = snapshot.data;
          final data = payload?.profile ?? {};
          final childrenCount = payload?.linkedChildrenCount ?? 0;

          final name = (() {
            final dn = (data['display_name'] as String?)?.trim();
            if (dn != null && dn.isNotEmpty) return dn;
            final n = (data['name'] as String?)?.trim();
            if (n != null && n.isNotEmpty) return n;
            return 'المستخدم';
          })();

          final nationalId = (data['national_id'] as String?)?.trim().isNotEmpty == true
              ? (data['national_id'] as String).trim()
              : 'غير متوفر';

          final phone = (data['phone_number'] as String?)?.trim().isNotEmpty == true
              ? (data['phone_number'] as String).trim()
              : 'غير متوفر';

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              // ── Gradient profile header ───────────────────────
              _AccountHeader(
                name: name,
                nationalId: nationalId,
                childrenCount: childrenCount,
              ),

              // ── Settings body ─────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Section: Personal info
                    _SectionLabel(label: 'المعلومات الشخصية'),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        AppSettingsTile(
                          icon: Icons.person_outline_rounded,
                          title: 'الاسم',
                          subtitle: name,
                        ),
                        const _Divider(),
                        AppSettingsTile(
                          icon: Icons.badge_outlined,
                          title: 'الرقم الوطني',
                          subtitle: nationalId,
                        ),
                        const _Divider(),
                        AppSettingsTile(
                          icon: Icons.phone_android_outlined,
                          title: 'رقم الهاتف',
                          subtitle: phone,
                          onTap: () => _openEditPhoneSheet(phone),
                          showArrow: true,
                        ),
                        const _Divider(),
                        AppSettingsTile(
                          icon: Icons.child_care_rounded,
                          title: 'عدد الأطفال المرتبطين',
                          subtitle: '$childrenCount أطفال',
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Section: Security
                    _SectionLabel(label: 'الأمان'),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        AppSettingsTile(
                          icon: Icons.lock_reset_rounded,
                          title: 'تغيير كلمة السر',
                          subtitle: 'تحديث كلمة المرور الخاصة بك',
                          onTap: _openChangePasswordSheet,
                          showArrow: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Logout button
                    OutlinedButton.icon(
                      onPressed: () => _logout(context),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('تسجيل الخروج'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kError,
                        side: BorderSide(color: kError.withValues(alpha: 0.6)),
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ACCOUNT HEADER
// ─────────────────────────────────────────────────────────────────────────────

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.name,
    required this.nationalId,
    required this.childrenCount,
  });

  final String name, nationalId;
  final int childrenCount;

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
      padding: EdgeInsets.fromLTRB(20, top + 20, 20, 28),
      child: Row(
        children: [
          // Text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الحساب الشخصي',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _HeaderChip(
                      icon: Icons.badge_outlined,
                      label: nationalId,
                    ),
                    _HeaderChip(
                      icon: Icons.child_care_rounded,
                      label: '$childrenCount أطفال',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Avatar circle
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.45),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0] : 'م',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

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
          Icon(icon, color: Colors.white70, size: 13),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SETTINGS HELPERS
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: kSecondaryText,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, indent: 56, endIndent: 16, color: Color(0xFFECEFF4));
  }
}
