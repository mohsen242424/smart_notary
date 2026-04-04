import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/login_screen.dart';
import 'screens/main_nav_shell.dart';
import 'screens/signup_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);

  const firebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyDWuZ4LZ-s1AE_aGSV2TF0-G8kFp00960M',
    appId: '1:1069412004891:android:5efa8145fb681cfabe74be',
    messagingSenderId: '1069412004891',
    projectId: 'child-9babf',
    storageBucket: 'child-9babf.firebasestorage.app',
  );
  await Firebase.initializeApp(
    options: kIsWeb
        ? const FirebaseOptions(
            apiKey: 'AIzaSyDWuZ4LZ-s1AE_aGSV2TF0-G8kFp00960M',
            appId: '1:1069412004891:web:YOUR_WEB_APP_ID',
            messagingSenderId: '1069412004891',
            projectId: 'child-9babf',
            storageBucket: 'child-9babf.appspot.com',
          )
        : firebaseOptions,
  );

  runApp(const ChildHealthApp());
}

class ChildHealthApp extends StatelessWidget {
  const ChildHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مناعة',
      locale: const Locale('ar', 'JO'),
      supportedLocales: const [Locale('ar', 'JO')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildManaaTheme(),
      home: const _AppEntry(),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final signedIn = snapshot.data != null;
          return signedIn ? const MainNavShell() : const ManaaStartScreen();
        },
      ),
    );
  }
}

class ManaaStartScreen extends StatelessWidget {
  const ManaaStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF7AAAD0);
    const Color brandBlue = Color(0xFF93B8D6);

    return Scaffold(
      backgroundColor: Colors.white,
      body: _ManaaStartBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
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
                              final wordmarkMaxW = (w - 8).clamp(200.0, 320.0);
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
                                  SizedBox(height: w < 360 ? 22 : 28),
                                  Semantics(
                                    label: 'مناعة',
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: wordmarkMaxW,
                                      ),
                                      child: Image.asset(
                                        'assets/images/manaa_wordmark.png',
                                        height: w < 360 ? 76 : 86,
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
                      stream: FirebaseFirestore.instance
                          .collection('test')
                          .snapshots(),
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

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('جاري الاتصال بقاعدة البيانات...'),
                              ],
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          text = 'حدث خطأ في الاتصال بقاعدة البيانات';
                        } else if (!snapshot.hasData) {
                          text = 'لا توجد بيانات حتى الآن';
                        } else {
                          text =
                              'متصل بقاعدة البيانات - السجلات: ${snapshot.data!.docs.length}';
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
                      label: const Text(
                        'تسجيل الدخول',
                        style: TextStyle(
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
                            builder: (_) => const SignupScreen(),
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
                      label: const Text(
                        'انشاء حساب',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE7ECF3))),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _BottomBarItem(
                    icon: Icons.help_outline_rounded,
                    label: 'المساعدة',
                  ),
                  _BottomBarItem(
                    icon: Icons.home_work_outlined,
                    label: 'الدخول',
                  ),
                  _BottomBarItem(
                    icon: Icons.health_and_safety_outlined,
                    label: 'المراكز الصحية',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

/// خلفية بيضاء مع تموج زهري/أزرق خفيف جداً (نفس ألوان العلامة في التطبيق).
class _ManaaStartBackdrop extends StatelessWidget {
  const _ManaaStartBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.white),
        CustomPaint(
          painter: _SubtleBrandWavesPainter(),
          child: const SizedBox.expand(),
        ),
        child,
      ],
    );
  }
}

class _SubtleBrandWavesPainter extends CustomPainter {
  static const _pink = Color(0xFFF4B5B7);
  static const _blue = Color(0xFF93B8D6);

  @override
  void paint(Canvas canvas, Size size) {
    void softBlob(Offset center, double radius, Color color, double peakAlpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: peakAlpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    softBlob(Offset(size.width * 0.9, size.height * 0.05), size.width * 0.58, _pink, 0.11);
    softBlob(Offset(size.width * 0.05, size.height * 0.32), size.width * 0.52, _blue, 0.09);
    softBlob(Offset(size.width * 0.82, size.height * 0.55), size.width * 0.48, _blue, 0.07);
    softBlob(Offset(size.width * 0.12, size.height * 0.78), size.width * 0.44, _pink, 0.08);
    softBlob(Offset(size.width * 0.55, size.height * 0.92), size.width * 0.5, _blue, 0.06);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF7F8791), size: 30),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF33363B),
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
