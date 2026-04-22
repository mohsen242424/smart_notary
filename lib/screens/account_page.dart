import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_localizations.dart';
import '../l10n/bilingual_fields.dart';

import '../auth/auth_service.dart';
import '../l10n/auth_messages.dart';
import '../providers/settings_providers.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';
import 'login_screen.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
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
        builder: (ctx, set) {
          final loc = AppLocalizations.of(ctx)!;
          return Padding(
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
                        child: const Icon(Icons.lock_reset_rounded, color: kPrimaryBlue, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        loc.changePasswordTitle,
                        style: const TextStyle(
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
                    controller: currentCtrl,
                    obscureText: obscure1,
                    decoration: InputDecoration(
                      labelText: loc.changePasswordCurrent,
                      suffixIcon: IconButton(
                        onPressed: () => set(() => obscure1 = !obscure1),
                        icon: Icon(obscure1 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? loc.validateEnterCurrentPassword : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: newCtrl,
                    obscureText: obscure2,
                    decoration: InputDecoration(
                      labelText: loc.changePasswordNew,
                      suffixIcon: IconButton(
                        onPressed: () => set(() => obscure2 = !obscure2),
                        icon: Icon(obscure2 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return loc.validateEnterNewPassword;
                      if (v.length < 6) return loc.validatePasswordMin6;
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: confirmCtrl,
                    obscureText: obscure3,
                    decoration: InputDecoration(
                      labelText: loc.changePasswordConfirm,
                      suffixIcon: IconButton(
                        onPressed: () => set(() => obscure3 = !obscure3),
                        icon: Icon(obscure3 ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return loc.validateConfirmPassword;
                      if (v != newCtrl.text) return loc.validatePasswordsMismatch;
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
                              await _auth.changePassword(
                                currentPassword: currentCtrl.text,
                                newPassword: newCtrl.text,
                              );
                              if (ctx.mounted) Navigator.of(ctx).pop();
                            } on AuthException catch (e) {
                              set(() => error = translateAuthException(loc, e));
                            } catch (_) {
                              set(() => error = loc.errorChangePasswordGeneric);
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
                    label: Text(busy ? loc.saving : loc.savePassword),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openEditPhoneSheet(String currentDisplay) async {
    final na = AppLocalizations.of(context)!.notAvailable;
    final initial = currentDisplay == na ? '' : currentDisplay;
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
        builder: (ctx, set) {
          final loc = AppLocalizations.of(ctx)!;
          return Padding(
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
                      Text(
                        loc.editPhoneTitle,
                        style: const TextStyle(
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
                    decoration: InputDecoration(
                      labelText: loc.fieldPhone,
                      hintText: loc.phoneHintExample,
                    ),
                    validator: (v) {
                      final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      if (d.length < 9) {
                        return loc.validatePhoneDigits;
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
                              set(() => error = translateAuthException(loc, e));
                            } catch (_) {
                              set(() => error = loc.errorSavePhone);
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
                    label: Text(busy ? loc.saving : loc.save),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    controller.dispose();
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final isEnglish = locale.languageCode == 'en';

    return Scaffold(
      backgroundColor: kPrimaryBackground,
      body: FutureBuilder<({Map<String, dynamic>? profile, int linkedChildrenCount})>(
        future: _accountFuture,
        builder: (context, snapshot) {
          final payload = snapshot.data;
          final data = payload?.profile ?? {};
          final childrenCount = payload?.linkedChildrenCount ?? 0;

          final name = localizedUserDisplayName(
            locale,
            data,
            l10n.userDefaultName,
          );

          final nationalId = (data['national_id'] as String?)?.trim().isNotEmpty == true
              ? (data['national_id'] as String).trim()
              : l10n.notAvailable;

          final phone = (data['phone_number'] as String?)?.trim().isNotEmpty == true
              ? (data['phone_number'] as String).trim()
              : l10n.notAvailable;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              _AccountHeader(
                l10n: l10n,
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
                    _SectionLabel(label: l10n.accountSectionPersonalInfo),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        AppSettingsTile(
                          icon: Icons.person_outline_rounded,
                          title: l10n.fieldName,
                          subtitle: name,
                        ),
                        const _Divider(),
                        AppSettingsTile(
                          icon: Icons.badge_outlined,
                          title: l10n.fieldNationalId,
                          subtitle: nationalId,
                        ),
                        const _Divider(),
                        AppSettingsTile(
                          icon: Icons.phone_android_outlined,
                          title: l10n.fieldPhone,
                          subtitle: phone,
                          onTap: () => _openEditPhoneSheet(phone),
                          showArrow: true,
                        ),
                        const _Divider(),
                        AppSettingsTile(
                          icon: Icons.child_care_rounded,
                          title: l10n.fieldLinkedChildrenCount,
                          subtitle: l10n.childrenCountLabel(childrenCount),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Section: Security
                    _SectionLabel(label: l10n.settings),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        AppSettingsTile(
                          icon: Icons.lock_reset_rounded,
                          title: l10n.changePasswordTitle,
                          subtitle: l10n.changePasswordSubtitle,
                          onTap: _openChangePasswordSheet,
                          showArrow: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    _SectionLabel(label: l10n.language),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        _LanguageToggleTile(
                          isEnglish: isEnglish,
                          onChanged: (value) {
                            ref.read(localeProvider.notifier).updateLanguage(value);
                          },
                          label: l10n.language,
                          activeLanguageLabel:
                              isEnglish ? l10n.languageEnglish : l10n.languageArabic,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Section: App Info
                    _SectionLabel(label: "معلومات التطبيق"),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        _CairoSettingsTile(
                          icon: Icons.gavel_rounded,
                          title: "الشروط والأحكام",
                        ),
                        const _Divider(),
                        _CairoSettingsTile(
                          icon: Icons.privacy_tip_rounded,
                          title: "سياسة الخصوصية",
                        ),
                        const _Divider(),
                        _CairoSettingsTile(
                          icon: Icons.info_rounded,
                          title: "عن التطبيق",
                          subtitle: "رقم الاصدار 1.0.0",
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Section: Help & Support
                    _SectionLabel(label: "المساعدة والدعم"),
                    const SizedBox(height: 8),
                    _SettingsCard(
                      children: [
                        _CairoSettingsTile(
                          icon: Icons.help_center_rounded,
                          title: "مركز المساعدة",
                        ),
                        const _Divider(),
                        _CairoSettingsTile(
                          icon: Icons.support_agent_rounded,
                          title: "تواصل معنا",
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Logout button
                    OutlinedButton.icon(
                      onPressed: () => _logout(context),
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.logout),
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
    required this.l10n,
    required this.name,
    required this.nationalId,
    required this.childrenCount,
  });

  final AppLocalizations l10n;
  final String name, nationalId;
  final int childrenCount;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Container(
      decoration: const BoxDecoration(
        gradient: kHeroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, top + 20, 20, 28),
      child: Row(
        children: [
          // Text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.accountPersonalTitle,
                  style: const TextStyle(color: Color(0xFF4A6572), fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    color: kDeepNavy,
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
                      label: l10n.childrenCountLabel(childrenCount),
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
              color: Colors.white.withValues(alpha: 0.6),
              boxShadow: const [
                BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8)),
              ],
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0] : l10n.letterDefaultAvatar,
                style: const TextStyle(
                  color: kDeepNavy,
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
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF4A6572), size: 13),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(color: kDeepNavy, fontSize: 12, fontWeight: FontWeight.w600)),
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
        borderRadius: BorderRadius.circular(30),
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

class _CairoSettingsTile extends StatelessWidget {
  const _CairoSettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            const Icon(
              Icons.chevron_left_rounded,
              color: Color(0xFFB5BCC5),
              size: 20,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kPrimaryText,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: GoogleFonts.cairo(
                        color: kSecondaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: kPrimaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: kPrimaryBlue, size: 20),
            ),
          ],
        ),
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

class _LanguageToggleTile extends StatelessWidget {
  const _LanguageToggleTile({
    required this.isEnglish,
    required this.onChanged,
    required this.label,
    required this.activeLanguageLabel,
  });

  final bool isEnglish;
  final ValueChanged<bool> onChanged;
  final String label;
  final String activeLanguageLabel;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: kPrimaryBlue.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.language_rounded, color: kPrimaryBlue, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(
          color: kPrimaryText,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        activeLanguageLabel,
        style: const TextStyle(color: kSecondaryText, fontSize: 12),
      ),
      trailing: Switch.adaptive(
        value: isEnglish,
        onChanged: onChanged,
        activeThumbColor: kPrimaryBlue,
      ),
    );
  }
}
