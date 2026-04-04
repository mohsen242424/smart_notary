import 'package:flutter/material.dart';

import '../../theme/brand_colors.dart';
import '../../widgets/app_ui.dart';

class StartHelpPage extends StatelessWidget {
  const StartHelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(
        title: const Text('المساعدة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            'مرحباً بك في تطبيق مناعة',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 8),
          Text(
            'هنا تجد إجابات سريعة عن الاستخدام. يمكنك تحديث هذه النصوص لاحقاً من دون تغيير هيكل الصفحة.',
            style: TextStyle(
              color: kSecondaryText,
              fontSize: 14,
              height: 1.45,
            ),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 20),
          AppCardBox(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.login_rounded, color: kPrimaryBlue, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'تسجيل الدخول وإنشاء حساب',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'استخدم الرقم الوطني وكلمة المرور في شاشة الدخول. إن لم يكن لديك حساب، اختر «إنشاء حساب» واتبع الخطوات.',
                  style: TextStyle(color: kSecondaryText, fontSize: 14, height: 1.45),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCardBox(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.child_care_rounded, color: kPrimaryBlue, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'الأطفال والمواعيد',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'بعد تسجيل الدخول يمكنك متابعة أطفالك، حجز مواعيد التطعيم، وعرض الشهادات من التبويبات السفلية.',
                  style: TextStyle(color: kSecondaryText, fontSize: 14, height: 1.45),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCardBox(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.map_outlined, color: kPrimaryBlue, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'المراكز الصحية',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'من تبويب «المراكز الصحية» في شريط البداية يمكنك الاطلاع على خريطة عمان ومعلومات مفيدة عن التطعيم في المراكز.',
                  style: TextStyle(color: kSecondaryText, fontSize: 14, height: 1.45),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCardBox(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.support_agent_rounded, color: kPrimaryBlue, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'تحتاج دعماً؟',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'للمسائل التقنية أو البيانات الطبية، تواصل مع الجهة المختصة أو المركز الصحي المعني.',
                  style: TextStyle(color: kSecondaryText, fontSize: 14, height: 1.45),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
