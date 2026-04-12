import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../login_screen.dart';
import '../signup_account_type_screen.dart';

/// محتوى تبويب «الدخول»: الشعار، اختبار الاتصال، أزرار تسجيل الدخول وإنشاء الحساب.
class StartHomeBody extends StatelessWidget {
  const StartHomeBody({super.key});

  static const Color primaryBlue = Color(0xFF7AAAD0);
  static const Color brandBlue = Color(0xFF93B8D6);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final logoSide = (w * 0.44).clamp(132.0, 168.0);
                  final wordmarkMaxW = (w - 8).clamp(220.0, 350.0);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        type: MaterialType.transparency,
                        elevation: 14,
                        shadowColor: brandBlue.withValues(alpha: 0.32),
                        surfaceTintColor: Colors.transparent,
                        shape: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: SizedBox(
                            width: logoSide,
                            height: logoSide,
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: w < 360 ? 14 : 18),
                      Semantics(
                        label: l10n.appTitle,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wordmarkMaxW,
                          ),
                          child: Image.asset(
                            'assets/images/manaa_wordmark.png',
                            height: w < 360 ? 84 : 98,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('test').snapshots(),
            builder: (context, snapshot) {
              final bool connected =
                  snapshot.hasData && !snapshot.hasError;
              final Color tileColor = connected
                  ? const Color(0xFFECF9EF)
                  : const Color(0xFFFFF0F0);
              final Color iconColor = connected
                  ? const Color(0xFF2C9A4B)
                  : const Color(0xFFC0392B);
              final String text;

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(l10n.startDbConnecting),
                    ],
                  ),
                );
              }

              if (snapshot.hasError) {
                text = l10n.startDbError;
              } else if (!snapshot.hasData) {
                text = l10n.startDbNoData;
              } else {
                text = l10n.startDbConnected(snapshot.data!.docs.length);
              }

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      connected
                          ? Icons.check_circle
                          : Icons.error_outline,
                      color: iconColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: iconColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              foregroundColor: Colors.white,
              elevation: 6,
              shadowColor: const Color(0x3D76A6C8),
              minimumSize: const Size(double.infinity, 58),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.login_rounded),
            label: Text(
              l10n.loginButton,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SignupAccountTypeScreen(),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: primaryBlue, width: 1.2),
              foregroundColor: primaryBlue,
              backgroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 58),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(
              l10n.startSignupTypo,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
