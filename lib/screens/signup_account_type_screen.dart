import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';
import 'signup_screen.dart';

/// خطوة ما قبل التسجيل: اختيار نوع الحساب (حالياً يتوفر مسار الأم والطفل فقط).
class SignupAccountTypeScreen extends StatelessWidget {
  const SignupAccountTypeScreen({super.key});

  static void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('سيتوفر هذا الخيار قريباً'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: kPrimaryBackground,
        appBar: AppBar(
          title: const Text('اختر نوع الحساب'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Text(
                'اختر النوع الأنسب لك قبل إنشاء الحساب',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 6),
              Text(
                'يمكنك لاحقاً توسيع التطبيق لأنواع أخرى من الحسابات.',
                style: TextStyle(
                  color: kSecondaryText,
                  fontSize: 13,
                  height: 1.35,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 20),
              _AccountTypeCard(
                title: 'الأم والطفل',
                description:
                    'متابعة سجل المطاعيم الوطني، مراقبة مراحل النمو، وتلقي تنبيهات بمواعيد الجرعات القادمة لأطفالك.',
                emphasized: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SignupScreen()),
                  );
                },
              ),
              const SizedBox(height: 14),
              _AccountTypeCard(
                title: 'المدارس',
                description:
                    'إدارة الشهادات الصحية المدرسية، توثيق الفحوصات الدورية للطلبة، والتأكد من استكمال مطاعيم الصف الأول والعاشر.',
                emphasized: false,
                comingSoonLabel: 'قريباً',
                onTap: () => _showComingSoon(context),
              ),
              const SizedBox(height: 14),
              _AccountTypeCard(
                title: 'الجامعات',
                description:
                    'الحصول على شهادة الخلو من الأمراض السارية لغايات التسجيل، ومتابعة الملف الطبي للطلبة داخل العيادات الجامعية.',
                emphasized: false,
                comingSoonLabel: 'قريباً',
                onTap: () => _showComingSoon(context),
              ),
            ],
          ),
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
                  color: emphasized ? kPrimaryText : kPrimaryText.withValues(alpha: 0.72),
                ),
                textAlign: TextAlign.right,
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
            color: emphasized ? kSecondaryText : kSecondaryText.withValues(alpha: 0.75),
          ),
          textAlign: TextAlign.right,
        ),
        if (emphasized) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'المتابعة',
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
              border: Border.all(color: kPrimaryBlue.withValues(alpha: 0.45), width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: kPrimaryBlue.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                const BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: content,
          ),
        ),
      );
    }

    return Opacity(
      opacity: 0.88,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AppCardBox(
            padding: const EdgeInsets.all(18),
            child: content,
          ),
        ),
      ),
    );
  }
}
