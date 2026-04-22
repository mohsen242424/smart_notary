import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../l10n/app_localizations.dart';
import '../login_screen.dart';
import '../signup_account_type_screen.dart';
import '../../widgets/app_ui.dart';

/// محتوى تبويب «الدخول»: الشعار بتصميم زجاجي مشع، وأزرار الدخول بحلة Material 3.
class StartHomeBody extends StatelessWidget {
  const StartHomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      backgroundColor: Colors.transparent, // Background handled by ManaaStartBackdrop
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final logoSide = (w * 0.45).clamp(140.0, 180.0);
          final wordmarkMaxW = (w - 32).clamp(240.0, 360.0);
          final bool isSmallScreen = h < 600;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      SizedBox(height: isSmallScreen ? 20 : h * 0.08),

                      // 1. Glowing Logo
                      Hero(
                        tag: 'app_logo',
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFB3E5FC).withValues(alpha: 0.6),
                                blurRadius: 50,
                                spreadRadius: 10,
                                offset: const Offset(0, 10),
                              ),
                              BoxShadow(
                                color: const Color(0xFFF8BBD0).withValues(alpha: 0.3),
                                blurRadius: 30,
                                spreadRadius: -5,
                                offset: const Offset(0, 20),
                              ),
                            ],
                          ),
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
                      
                      SizedBox(height: isSmallScreen ? 30 : 40),

                      // 2. Wordmark Logo
                      Semantics(
                        label: l10n.appTitle,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wordmarkMaxW,
                          ),
                          child: Image.asset(
                            'assets/images/manaa_wordmark.png',
                            height: isSmallScreen ? 90 : 100,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // 3. Welcome Subtitle
                      Container(
                        constraints: const BoxConstraints(minHeight: 60),
                        alignment: Alignment.topCenter,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _AnimatedTypewriterText(
                          text: "مرحبا بك في تطبيق مناعة .... خطوتك الأولى نحو حياة اكثر اماناً وصحه لأطفالك",
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4A6572),
                            height: 1.4,
                          ),
                        ),
                      ),
                      
                      const Spacer(),
                      SizedBox(height: isSmallScreen ? 20 : 40),

                      // 4. Action Buttons Container (Glassmorphism)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.8),
                                width: 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0C000000),
                                  blurRadius: 16,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppGradientButton(
                                  label: l10n.loginButton,
                                  icon: Icons.login_rounded,
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const LoginScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const SignupAccountTypeScreen(),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xFFB3E5FC), 
                                      width: 2.0,
                                    ),
                                    foregroundColor: const Color(0xFF1E3A5F),
                                    backgroundColor: Colors.white.withValues(alpha: 0.5),
                                    minimumSize: const Size(double.infinity, 56),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 22),
                                  label: Text(
                                    l10n.startSignupTypo,
                                    style: GoogleFonts.cairo(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: isSmallScreen ? 20 : 40),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AnimatedTypewriterText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const _AnimatedTypewriterText({
    required this.text,
    this.style,
  });

  @override
  State<_AnimatedTypewriterText> createState() => _AnimatedTypewriterTextState();
}

class _AnimatedTypewriterTextState extends State<_AnimatedTypewriterText> {
  String _displayedText = "";
  int _currentIndex = 0;
  bool _isDeleting = false;
  bool _mounted = true;

  @override
  void initState() {
    super.initState();
    _animateText();
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  void _animateText() async {
    while (_mounted) {
      if (!_isDeleting) {
        if (_currentIndex < widget.text.length) {
          _currentIndex++;
          if (_mounted) {
            setState(() {
              _displayedText = widget.text.substring(0, _currentIndex);
            });
          }
          await Future.delayed(const Duration(milliseconds: 30)); // سرعة الكتابة
        } else {
          await Future.delayed(const Duration(seconds: 4)); // فترة الانتظار بعد اكتمال النص
          _isDeleting = true;
        }
      } else {
        if (_currentIndex > 0) {
          _currentIndex--;
          if (_mounted) {
            setState(() {
              _displayedText = widget.text.substring(0, _currentIndex);
            });
          }
          await Future.delayed(const Duration(milliseconds: 15)); // سرعة الحذف أسرع
        } else {
          _isDeleting = false;
          await Future.delayed(const Duration(milliseconds: 500)); // وقفة قصيرة قبل البدء من جديد
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      "$_displayedText|",
      textAlign: TextAlign.center,
      style: widget.style,
    );
  }
}

