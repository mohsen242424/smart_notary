
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../l10n/long_copy.dart';
import '../preferences/support_contact_prefs.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';

const String kTipsInstagramUrl = 'https://instagram.com/';
const String kTipsFacebookUrl = 'https://facebook.com/';

class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  String _k(BuildContext context, String key) => LongCopy.of(context, key);

  List<String> _kl(BuildContext context, String key) =>
      LongCopy.lines(context, key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      body: ListView(
        padding: EdgeInsets.zero,
        physics: const BouncingScrollPhysics(),
        children: [
          // 1. Premium Hero Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFB3E5FC), Color(0xFFF8BBD0)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(45),
                bottomRight: Radius.circular(45),
              ),
              boxShadow: [
                BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tipsHeroTitle,
                  style: const TextStyle(
                    color: Color(0xFF1E3A5F),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.tipsHeroSubtitle,
                  style: const TextStyle(
                    color: Color(0xFF4A6572),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionCard(
                  icon: Icons.shield_rounded,
                  title: _k(context, 'tips_s1_title'),
                  subtitle: _k(context, 'tips_s1_subtitle'),
                  intro: _k(context, 'tips_s1_intro'),
                  bullets: [
                    _k(context, 'tips_s1_b1'),
                    _k(context, 'tips_s1_b2'),
                    _k(context, 'tips_s1_b3'),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.calendar_month_rounded,
                  title: _k(context, 'tips_s2_title'),
                  intro: _k(context, 'tips_s2_intro'),
                  extra: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch1_title'),
                        lines: _kl(context, 'tips_sch1_body'),
                      ),
                      const SizedBox(height: 16),
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch2_title'),
                        lines: _kl(context, 'tips_sch2_body'),
                      ),
                      const SizedBox(height: 16),
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch3_title'),
                        lines: _kl(context, 'tips_sch3_body'),
                      ),
                      const SizedBox(height: 16),
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch4_title'),
                        lines: _kl(context, 'tips_sch4_body'),
                      ),
                      const SizedBox(height: 16),
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch5_title'),
                        lines: _kl(context, 'tips_sch5_body'),
                      ),
                      const SizedBox(height: 16),
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch6_title'),
                        lines: _kl(context, 'tips_sch6_body'),
                      ),
                      const SizedBox(height: 16),
                      _ScheduleBlock(
                        title: _k(context, 'tips_sch7_title'),
                        lines: _kl(context, 'tips_sch7_body'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.warning_amber_rounded,
                  title: _k(context, 'tips_s3_title'),
                  bullets: [
                    _k(context, 'tips_s3_b1'),
                    _k(context, 'tips_s3_b2'),
                    _k(context, 'tips_s3_b3'),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.healing_rounded,
                  title: _k(context, 'tips_s4_title'),
                  intro: _k(context, 'tips_s4_intro'),
                  bullets: [
                    _k(context, 'tips_s4_b1'),
                    _k(context, 'tips_s4_b2'),
                    _k(context, 'tips_s4_b3'),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.family_restroom_rounded,
                  title: _k(context, 'tips_s5_title'),
                  bullets: [
                    _k(context, 'tips_s5_b1'),
                    _k(context, 'tips_s5_b2'),
                    _k(context, 'tips_s5_b3'),
                  ],
                ),
                
                const SizedBox(height: 48),
                Text(
                  l10n.faqTitle,
                  style: const TextStyle(
                    color: Color(0xFF1E3A5F),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 16),
                _FaqTile(
                  question: _k(context, 'tips_faq1_q'),
                  answer: _k(context, 'tips_faq1_a'),
                ),
                _FaqTile(
                  question: _k(context, 'tips_faq2_q'),
                  answer: _k(context, 'tips_faq2_a'),
                ),
                _FaqTile(
                  question: _k(context, 'tips_faq3_q'),
                  answer: _k(context, 'tips_faq3_a'),
                ),
                _FaqTile(
                  question: _k(context, 'tips_faq4_q'),
                  answer: _k(context, 'tips_faq4_a'),
                ),
                _FaqTile(
                  question: _k(context, 'tips_faq5_q'),
                  answer: _k(context, 'tips_faq5_a'),
                ),
                _FaqTile(
                  question: _k(context, 'tips_faq6_q'),
                  answer: _k(context, 'tips_faq6_a'),
                ),
                _FaqTile(
                  question: _k(context, 'tips_faq7_q'),
                  answer: _k(context, 'tips_faq7_a'),
                ),
                
                const SizedBox(height: 40),
                const _ContactStrip(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactStrip extends StatelessWidget {
  const _ContactStrip();

  static final String _hotline = SupportContactPrefs.defaultHotlineDisplay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final telUri = SupportContactPrefs.telUri(_hotline);
    final waUri = SupportContactPrefs.whatsappUri(_hotline);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(color: Color(0x0C000000), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF2FB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.support_agent_rounded, color: Color(0xFF2E86DE), size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.helpSupportTitle,
                  style: const TextStyle(color: Color(0xFF1E3A5F), fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.helpSupportIntro,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 15, height: 1.5, fontWeight: FontWeight.w600),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 28),
          AppGradientButton(
            label: _hotline,
            icon: Icons.call_rounded,
            onPressed: () => _open(context, telUri),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              _SocialChip(
                icon: Icons.chat_rounded,
                label: l10n.labelWhatsapp,
                color: const Color(0xFF25D366),
                onTap: () => _open(context, waUri),
              ),
              _SocialChip(
                icon: Icons.camera_alt_rounded,
                label: l10n.labelInstagram,
                color: const Color(0xFFE1306C),
                onTap: () => _open(context, Uri.parse(kTipsInstagramUrl)),
              ),
              _SocialChip(
                icon: Icons.facebook_rounded,
                label: l10n.labelFacebook,
                color: const Color(0xFF1877F2),
                onTap: () => _open(context, Uri.parse(kTipsFacebookUrl)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _open(BuildContext context, Uri uri) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotOpenLink)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotOpenLink)),
        );
      }
    }
  }
}

class _SocialChip extends StatelessWidget {
  const _SocialChip({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    this.subtitle,
    this.intro,
    this.bullets = const [],
    this.extra,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? intro;
  final List<String> bullets;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 20, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Elegant Header inside card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Icon(icon, color: const Color(0xFF7AAAD0), size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(color: Color(0xFF1E3A5F), fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          subtitle!,
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // White Body content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (intro != null) ...[
                  Text(
                    intro!,
                    style: const TextStyle(color: Color(0xFF475569), fontSize: 15, height: 1.6, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: bullets.isNotEmpty ? 20 : 0),
                ],
                if (bullets.isNotEmpty)
                  ...bullets.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF8BBD0),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            b,
                            style: const TextStyle(color: Color(0xFF475569), fontSize: 15, height: 1.6, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  )),
                if (extra != null) ...[
                  const SizedBox(height: 8),
                  extra!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleBlock extends StatelessWidget {
  const _ScheduleBlock({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // Very light soft blue-grey
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF7AAAD0), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Color(0xFF1E3A5F), fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...lines.map((l) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, height: 1.5, fontWeight: FontWeight.w600),
                ),
              )),
        ],
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _open ? const Color(0xFFB3E5FC).withValues(alpha: 0.3) : const Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: AnimatedRotation(
                      turns: _open ? 0.5 : 0, // rotate arrow perfectly
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.fastOutSlowIn,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _open ? const Color(0xFF1E3A5F) : const Color(0xFF64748B),
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.question,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: _open ? const Color(0xFF1E3A5F) : const Color(0xFF334155),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.fastOutSlowIn,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(64, 0, 24, 24),
                    child: Text(
                      widget.answer,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                        height: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
