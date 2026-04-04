import 'package:flutter/material.dart';

import '../auth/auth_service.dart';
import '../widgets/app_ui.dart';
import 'login_screen.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _auth = AuthService();
  late final Future<Map<String, dynamic>?> _profileFuture = _auth.getCurrentUserProfile();

  Future<void> _logout(BuildContext context) async {
    await _auth.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _openChangePasswordSheet() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var obscure1 = true;
    var obscure2 = true;
    var obscure3 = true;
    var busy = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'تغيير كلمة السر',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    if (error != null) ...[
                      AppHintBanner(message: error!, error: true),
                      const SizedBox(height: 10),
                    ],
                    TextFormField(
                      controller: currentController,
                      obscureText: obscure1,
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور الحالية',
                        suffixIcon: IconButton(
                          onPressed: () => setSheetState(() => obscure1 = !obscure1),
                          icon: Icon(
                            obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'أدخل كلمة المرور الحالية' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: newController,
                      obscureText: obscure2,
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور الجديدة',
                        suffixIcon: IconButton(
                          onPressed: () => setSheetState(() => obscure2 = !obscure2),
                          icon: Icon(
                            obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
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
                      controller: confirmController,
                      obscureText: obscure3,
                      decoration: InputDecoration(
                        labelText: 'تأكيد كلمة المرور الجديدة',
                        suffixIcon: IconButton(
                          onPressed: () => setSheetState(() => obscure3 = !obscure3),
                          icon: Icon(
                            obscure3 ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'أعد تأكيد كلمة المرور';
                        if (v != newController.text) return 'كلمتا المرور غير متطابقتين';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setSheetState(() {
                                busy = true;
                                error = null;
                              });
                              try {
                                await _auth.changePassword(
                                  currentPassword: currentController.text,
                                  newPassword: newController.text,
                                );
                                if (ctx.mounted) Navigator.of(ctx).pop();
                              } on AuthException catch (e) {
                                setSheetState(() => error = e.message);
                              } catch (_) {
                                setSheetState(() => error = 'حدث خطأ أثناء تغيير كلمة السر');
                              } finally {
                                setSheetState(() => busy = false);
                              }
                            },
                      icon: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.lock_reset_rounded),
                      label: Text(busy ? 'جاري الحفظ...' : 'حفظ كلمة المرور'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الحساب')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          final data = snapshot.data ?? {};
          final name = ((data['display_name'] as String?)?.trim().isNotEmpty ?? false)
              ? (data['display_name'] as String).trim()
              : (((data['name'] as String?)?.trim().isNotEmpty ?? false)
                    ? (data['name'] as String).trim()
                    : 'المستخدم');
          final nationalId = ((data['national_id'] as String?)?.trim().isNotEmpty ?? false)
              ? (data['national_id'] as String).trim()
              : 'غير متوفر';
          final relatedChildren = data['related_children'];
          final childrenCount = relatedChildren is List ? relatedChildren.length : 0;
          final phone = ((data['phone_number'] as String?)?.trim().isNotEmpty ?? false)
              ? (data['phone_number'] as String).trim()
              : 'غير متوفر';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCardBox(
                radius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('الرقم الوطني: $nationalId'),
                    const SizedBox(height: 4),
                    Text('عدد الأطفال: $childrenCount'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppSettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'المعلومات الشخصية',
                subtitle: 'الاسم، الرقم الوطني، البريد',
              ),
              const SizedBox(height: 10),
              AppSettingsTile(
                icon: Icons.phone_android_outlined,
                title: 'رقم الهاتف المرتبط',
                subtitle: phone,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _openChangePasswordSheet,
                icon: const Icon(Icons.lock_reset_rounded),
                label: const Text('تغيير كلمة السر'),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج'),
              ),
            ],
          );
        },
      ),
    );
  }
}

