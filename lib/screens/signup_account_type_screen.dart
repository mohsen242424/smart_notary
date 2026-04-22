import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';
import 'signup_screen.dart';

/// خطوة ما قبل التسجيل: اختيار نوع الحساب (حالياً يتوفر مسار الأم والطفل فقط).
class SignupAccountTypeScreen extends StatelessWidget {
  const SignupAccountTypeScreen({super.key});

  static void _showComingSoon(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.optionComingSoonSnackbar),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 36),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: kDeepNavy, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.accountTypeTitle,
                    style: const TextStyle(
                      color: kDeepNavy,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.accountTypeSubtitle,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.accountTypeFooterNote,
                    style: const TextStyle(
                      color: kSecondaryText,
                      fontSize: 13,
                      height: 1.35,
                    ),
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 20),
                  _AccountTypeCard(
                    title: l10n.accountTypeParentTitle,
                    description: l10n.accountTypeParentDesc,
                    emphasized: true,
                    onTap: () {
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(builder: (_) => const SignupScreen()));
                    },
                  ),
                  const SizedBox(height: 14),
                  _AccountTypeCard(
                    title: l10n.accountTypeSchoolsTitle,
                    description: l10n.accountTypeSchoolsDesc,
                    emphasized: false,
                    comingSoonLabel: l10n.comingSoon,
                    onTap: () => _showComingSoon(context),
                  ),
                  const SizedBox(height: 14),
                  _AccountTypeCard(
                    title: l10n.accountTypeUniTitle,
                    description: l10n.accountTypeUniDesc,
                    emphasized: false,
                    comingSoonLabel: l10n.comingSoon,
                    onTap: () => _showComingSoon(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTypeCard extends StatelessWidget {
  const _AccountTypeCard({
    required this.title,
    required this.description,
    required this.emphasized,
    this.comingSoonLabel,
    this.onTap,
  });

  final String title;
  final String description;
  final bool emphasized;
  final String? comingSoonLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: emphasized
                      ? kPrimaryText
                      : kPrimaryText.withValues(alpha: 0.72),
                ),
                textAlign: TextAlign.start,
              ),
            ),
            if (comingSoonLabel != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: kSecondaryText.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  comingSoonLabel!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: kSecondaryText.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: emphasized
                ? kSecondaryText
                : kSecondaryText.withValues(alpha: 0.75),
          ),
          textAlign: TextAlign.start,
        ),
        if (emphasized) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                l10n.continueLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: kPrimaryBlue,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_left_rounded, color: kPrimaryBlue, size: 22),
            ],
          ),
        ],
      ],
    );

    if (emphasized) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
              border: Border.all(color: kPrimaryBlue.withValues(alpha: 0.22)),
            ),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            child: content,
          ),
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Opacity(
          opacity: 0.92,
          child: AppCardBox(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            radius: 22,
            child: content,
          ),
        ),
      ),
    );
  }
}
