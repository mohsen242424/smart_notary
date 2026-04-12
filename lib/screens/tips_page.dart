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
      appBar: AppBar(
        title: Text(l10n.tipsPageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            l10n.tipsHeroTitle,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.tipsHeroSubtitle,
            style: TextStyle(color: kSecondaryText, fontSize: 13, height: 1.4),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 16),
          _SectionCard(
            icon: Icons.shield_outlined,
            title: _k(context, 'tips_s1_title'),
            subtitle: _k(context, 'tips_s1_subtitle'),
            intro: _k(context, 'tips_s1_intro'),
            bullets: [
              _k(context, 'tips_s1_b1'),
              _k(context, 'tips_s1_b2'),
              _k(context, 'tips_s1_b3'),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.calendar_month_outlined,
            title: _k(context, 'tips_s2_title'),
            intro: _k(context, 'tips_s2_intro'),
            extra: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ScheduleBlock(
                  title: _k(context, 'tips_sch1_title'),
                  lines: _kl(context, 'tips_sch1_body'),
                ),
                const SizedBox(height: 12),
                _ScheduleBlock(
                  title: _k(context, 'tips_sch2_title'),
                  lines: _kl(context, 'tips_sch2_body'),
                ),
                const SizedBox(height: 12),
                _ScheduleBlock(
                  title: _k(context, 'tips_sch3_title'),
                  lines: _kl(context, 'tips_sch3_body'),
                ),
                const SizedBox(height: 12),
                _ScheduleBlock(
                  title: _k(context, 'tips_sch4_title'),
                  lines: _kl(context, 'tips_sch4_body'),
                ),
                const SizedBox(height: 12),
                _ScheduleBlock(
                  title: _k(context, 'tips_sch5_title'),
                  lines: _kl(context, 'tips_sch5_body'),
                ),
                const SizedBox(height: 12),
                _ScheduleBlock(
                  title: _k(context, 'tips_sch6_title'),
                  lines: _kl(context, 'tips_sch6_body'),
                ),
                const SizedBox(height: 12),
                _ScheduleBlock(
                  title: _k(context, 'tips_sch7_title'),
                  lines: _kl(context, 'tips_sch7_body'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.warning_amber_rounded,
            title: _k(context, 'tips_s3_title'),
            bullets: [
              _k(context, 'tips_s3_b1'),
              _k(context, 'tips_s3_b2'),
              _k(context, 'tips_s3_b3'),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.healing_outlined,
            title: _k(context, 'tips_s4_title'),
            intro: _k(context, 'tips_s4_intro'),
            bullets: [
              _k(context, 'tips_s4_b1'),
              _k(context, 'tips_s4_b2'),
              _k(context, 'tips_s4_b3'),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.family_restroom_outlined,
            title: _k(context, 'tips_s5_title'),
            bullets: [
              _k(context, 'tips_s5_b1'),
              _k(context, 'tips_s5_b2'),
              _k(context, 'tips_s5_b3'),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.faqTitle,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 16),
          const _ContactStrip(),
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

    return AppCardBox(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.support_agent_outlined, color: kPrimaryBlue, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.helpSupportTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.helpSupportIntro,
            style: TextStyle(color: kSecondaryText, fontSize: 13, height: 1.4),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _SocialChip(
                icon: Icons.phone_in_talk_outlined,
                label: l10n.labelHotline,
                onTap: () => _open(context, telUri),
              ),
              _SocialChip(
                icon: Icons.chat_outlined,
                label: l10n.labelWhatsapp,
                onTap: () => _open(context, waUri),
              ),
              _SocialChip(
                icon: Icons.camera_alt_outlined,
                label: l10n.labelInstagram,
                onTap: () => _open(context, Uri.parse(kTipsInstagramUrl)),
              ),
              _SocialChip(
                icon: Icons.facebook_outlined,
                label: l10n.labelFacebook,
                onTap: () => _open(context, Uri.parse(kTipsFacebookUrl)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton.icon(
              onPressed: () => _open(context, telUri),
              icon: const Icon(Icons.call_outlined, size: 18, color: kPrimaryBlue),
              label: Text(
                _hotline,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: kPrimaryBlue,
                  fontSize: 15,
                ),
              ),
            ),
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
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kPrimaryBlue.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: kPrimaryBlue),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: kPrimaryText,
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
    return AppCardBox(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: kPrimaryBlue, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.start,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: kSecondaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (intro != null) ...[
            const SizedBox(height: 12),
            Text(
              intro!,
              style: const TextStyle(
                color: kSecondaryText,
                fontSize: 14,
                height: 1.55,
              ),
              textAlign: TextAlign.start,
            ),
          ],
          if (bullets.isNotEmpty) ...[
            SizedBox(height: intro != null ? 10 : 12),
            ...bullets.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: kPrimaryBlue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        b,
                        style: const TextStyle(
                          color: kSecondaryText,
                          fontSize: 14,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (extra != null) ...[
            const SizedBox(height: 12),
            extra!,
          ],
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
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kPrimaryBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: kPrimaryText,
            ),
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 8),
          ...lines.map(
            (l) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                l,
                style: const TextStyle(
                  color: kSecondaryText,
                  fontSize: 13,
                  height: 1.45,
                ),
                textAlign: TextAlign.start,
              ),
            ),
          ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCardBox(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _open = !_open),
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: _open ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: kPrimaryBlue,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.question,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.35,
                          color: kPrimaryText,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Text(
                  widget.answer,
                  style: const TextStyle(
                    color: kSecondaryText,
                    fontSize: 14,
                    height: 1.55,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
              crossFadeState:
                  _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      ),
    );
  }
}
