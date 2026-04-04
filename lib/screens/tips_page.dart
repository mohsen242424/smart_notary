import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../preferences/support_contact_prefs.dart';
import '../theme/brand_colors.dart';
import '../widgets/app_ui.dart';

/// روابط السوشال الافتراضية (يمكن لاحقاً جعلها قابلة للتعديل أيضاً).
const String kTipsInstagramUrl = 'https://instagram.com/';
const String kTipsFacebookUrl = 'https://facebook.com/';

class TipsPage extends StatefulWidget {
  const TipsPage({super.key});

  @override
  State<TipsPage> createState() => _TipsPageState();
}

class _TipsPageState extends State<TipsPage> {
  String _hotlineDisplay = SupportContactPrefs.defaultHotlineDisplay;

  @override
  void initState() {
    super.initState();
    SupportContactPrefs.getHotlineDisplay().then((h) {
      if (!mounted) return;
      setState(() {
        _hotlineDisplay = SupportContactPrefs.displayFromStored(h);
      });
    });
  }

  Future<void> _editHotline() async {
    final controller = TextEditingController(text: _hotlineDisplay);
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تعديل رقم الخط الساخن'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'مثال: 0791234567',
              ),
              validator: (v) {
                final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (d.length < 9) {
                  return 'أدخل رقماً صحيحاً (لا يقل عن 9 أرقام)';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      final normalized =
          SupportContactPrefs.normalizeForStorage(controller.text);
      await SupportContactPrefs.setHotlineDisplay(normalized);
      setState(() {
        _hotlineDisplay =
            SupportContactPrefs.displayFromStored(normalized);
      });
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryBackground,
      appBar: AppBar(
        title: const Text('نصائح'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(
            'دليل الوالدين لمطاعيم الطفل في الأردن',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 6),
          Text(
            'معلومات عامة وموثوقة؛ استشر دائماً الطاقم الطبي عند الشك.',
            style: TextStyle(color: kSecondaryText, fontSize: 13, height: 1.4),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 16),
          _SectionCard(
            icon: Icons.shield_outlined,
            title: 'أولاً: لماذا المطاعيم؟',
            subtitle: 'درع طفلك الحصين',
            intro:
                'المطاعيم هي وسيلة آمنة وفعالة لحماية طفلك من أمراض خطيرة قد تؤدي إلى مضاعفات دائمة. تعمل المطاعيم على تحفيز جهاز المناعة لإنتاج أجسام مضادة تتعرف على الفيروسات والبكتيريا وتقتلها قبل أن تسبب المرض.',
            bullets: const [
              'حماية الطفل من الإعاقات (مثل شلل الأطفال).',
              'تقليل نسبة الوفيات الناتجة عن الأمراض المعدية.',
              'حماية المجتمع ككل من خلال «مناعة القطيع».',
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.calendar_month_outlined,
            title: 'ثانياً: جدول المطاعيم الوطني الأردني',
            intro:
                'يعتمد الأردن جدولاً دقيقاً يغطي أهم الأمراض. فيما يلي تفاصيل لكل مرحلة عمرية:',
            extra: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                _ScheduleBlock(
                  title: '1. عند الولادة (مباشرة)',
                  lines: [
                    'المطعوم: السل (BCG).',
                    'يحمي من: التدرن الرئوي (السل).',
                    'الأعراض الجانبية: ندبة صغيرة مكان الإبرة تظهر بعد أسابيع.',
                  ],
                ),
                SizedBox(height: 12),
                _ScheduleBlock(
                  title: '2. عمر شهرين (الجرعة الأولى)',
                  lines: [
                    'المطاعيم: المطعوم السداسي (الديفتيريا، الكزاز، السعال الديكي، هيموفيلس أنفلونزا، الكبد الوبائي ب، شلل الأطفال غير المنشط) + شلل الأطفال الفموي.',
                    'الأعراض الجانبية: ارتفاع بسيط في الحرارة، ألم واحمرار مكان الحقن، بكاء مستمر لفترة قصيرة.',
                  ],
                ),
                SizedBox(height: 12),
                _ScheduleBlock(
                  title: '3. عمر 3 شهور (الجرعة الثانية)',
                  lines: [
                    'المطاعيم: المطعوم السداسي + شلل الأطفال الفموي.',
                    'ملاحظة: تكرار الجرعات ضروري لبناء مناعة كاملة.',
                  ],
                ),
                SizedBox(height: 12),
                _ScheduleBlock(
                  title: '4. عمر 4 شهور (الجرعة الثالثة)',
                  lines: [
                    'المطاعيم: المطعوم السداسي + شلل الأطفال الفموي.',
                  ],
                ),
                SizedBox(height: 12),
                _ScheduleBlock(
                  title: '5. عمر 9 شهور',
                  lines: [
                    'المطعوم: مطعوم الحصبة المنفرد.',
                    'الأعراض الجانبية: طفح جلدي خفيف بعد أسبوع، حرارة بسيطة.',
                  ],
                ),
                SizedBox(height: 12),
                _ScheduleBlock(
                  title: '6. عمر سنة (12 شهر)',
                  lines: [
                    'المطعوم: MMR1 (الحصبة، النكاف، الحصبة الألمانية).',
                    'الأعراض الجانبية: تورم الغدد تحت الأذن (نادر)، حرارة خفيفة.',
                  ],
                ),
                SizedBox(height: 12),
                _ScheduleBlock(
                  title: '7. عمر 18 شهر (الجرعة المدعمة)',
                  lines: [
                    'المطاعيم: MMR2 + مطعوم الثلاثي (DTP) + شلل الأطفال الفموي.',
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.warning_amber_rounded,
            title: 'ثالثاً: ما هي مضار إهمال المطاعيم؟',
            bullets: const [
              'عودة الأمراض المنقرضة: إهمال التطعيم قد يؤدي لعودة شلل الأطفال أو الحصبة للظهور في المجتمع.',
              'مضاعفات خطيرة: الأمراض التي تحمي منها المطاعيم قد تسبب التهاب الدماغ، فقدان السمع، أو تلف الرئتين.',
              'العدوى الجماعية: الطفل غير المطعم قد ينقل العدوى للأطفال الأصغر سناً الذين لم يحصلوا على مطاعيمهم بعد.',
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.healing_outlined,
            title: 'رابعاً: كيفية التعامل مع الأعراض الجانبية',
            intro:
                'الأعراض الجانبية علامة على أن جسم الطفل يبني المناعة، وهي طبيعية وتزول خلال 48 ساعة تقريباً.',
            bullets: const [
              'الحرارة: استخدم خافض الحرارة (باراسيتامول) حسب استشارة الطبيب وبناءً على وزن الطفل.',
              'ألم مكان الحقن: ضع كمادات ماء فاتر (ليست باردة جداً) على مكان الحقن لتقليل التورم.',
              'الخمول: اسمح للطفل بالراحة وزيادة السوائل أو الرضاعة.',
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            icon: Icons.family_restroom_outlined,
            title: 'خامساً: نصائح عامة للأهل',
            bullets: const [
              'الالتزام بالمواعيد: لا تؤخر الموعد إلا في حالات المرض الشديد (حرارة عالية جداً)، أما الرشح البسيط فلا يمنع التطعيم.',
              'إحضار الكرت الصحي: اصطحب «كرت المطعوم» الورقي لتوثيقه، وتأكد من تحديثه في التطبيق.',
              'هدئ طفلك: الرضاعة الطبيعية أو حمل الطفل بعد التطعيم مباشرة يساعده على الهدوء وتقليل التوتر.',
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'الأسئلة الشائعة',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 10),
          const _FaqTile(
            question:
                'هل يمكن تطعيم طفلي إذا كان يعاني من رشح أو ارتفاع بسيط في الحرارة؟',
            answer:
                'نعم، طبعاً. الرشح البسيط، الإسهال الخفيف، أو الارتفاع الطفيف في درجات الحرارة لا يمنع التطعيم. فقط في حالات المرض الشديد أو الحرارة العالية جداً يُفضل استشارة الطبيب لتأجيل الموعد بضعة أيام.',
          ),
          const _FaqTile(
            question: 'ماذا أفعل إذا فاتني موعد المطعوم المحدد؟',
            answer:
                'لا داعي للقلق، لكن لا تتأخر أكثر. التوجه لأقرب مركز صحي فور تذكرك هو الحل الأمثل. نظام التطعيم في الأردن مرن، والممرض/ة سيقوم بتعديل الجدول لضمان حصول طفلك على الجرعات الفائتة بأمان. (تذكر تحديث الموعد في تطبيق مناعة!)',
          ),
          const _FaqTile(
            question: 'هل المطاعيم تسبب التوحد؟',
            answer:
                'هذه إشاعة غير صحيحة تماماً. أثبتت الدراسات العالمية الواسعة والموثقة لسنوات طويلة أنه لا توجد أي علاقة بين المطاعيم ومرض التوحد. المطاعيم تخضع لاختبارات أمان صارمة جداً قبل اعتمادها من وزارة الصحة ومنظمة الصحة العالمية.',
          ),
          const _FaqTile(
            question: 'لماذا يحتاج طفلي لأكثر من جرعة لنفس المطعوم؟',
            answer:
                'الجسم يحتاج أحياناً لـ «جرعات مدعمة» لبناء مناعة قوية وطويلة الأمد. الجرعة الأولى تبدأ ببناء الحماية، والجرعات التالية تتأكد من أن جهاز المناعة «تذكر» الفيروس وأصبح مستعداً لمحاربته لسنوات طويلة.',
          ),
          const _FaqTile(
            question:
                'هل يمكن إعطاء خافض حرارة للطفل «قبل» المطعوم لتجنب الحرارة؟',
            answer:
                'لا يُنصح بذلك. يفضل إعطاء خافض الحرارة (مثل الباراسيتامول) بعد المطعوم فقط إذا ارتفعت حرارة الطفل فعلياً أو شعر بالألم، وذلك لضمان أن جهاز المناعة يتفاعل مع المطعوم بأفضل صورة ممكنة.',
          ),
          const _FaqTile(
            question:
                'لماذا يُعطى مطعوم شلل الأطفال «نقطاً في الفم» وأحياناً «إبرة»؟',
            answer:
                'في الأردن، نستخدم النوعين لضمان حماية مزدوجة. النقط (الفموي) تحمي الأمعاء وتمنع انتشار الفيروس في البيئة، بينما الإبرة (العضلي) تعطي مناعة قوية جداً في الدم. هذا المزيج هو ما جعل الأردن خالياً من شلل الأطفال لسنوات طويلة.',
          ),
          const _FaqTile(
            question:
                'هل المطاعيم في المراكز الصحية الحكومية تختلف عن العيادات الخاصة؟',
            answer:
                'إطلاقاً. البرنامج الوطني للتطعيم في الأردن يوفر أفضل وأنقى أنواع المطاعيم العالمية في جميع المراكز الصحية الحكومية مجاناً لجميع الأطفال المقيمين على أرض المملكة بغض النظر عن جنسيتهم.',
          ),
          const SizedBox(height: 16),
          _ContactStrip(
            hotlineDisplay: _hotlineDisplay,
            onEditHotline: _editHotline,
          ),
        ],
      ),
    );
  }
}

class _ContactStrip extends StatelessWidget {
  const _ContactStrip({
    required this.hotlineDisplay,
    required this.onEditHotline,
  });

  final String hotlineDisplay;
  final VoidCallback onEditHotline;

  @override
  Widget build(BuildContext context) {
    final telUri = SupportContactPrefs.telUri(hotlineDisplay);
    final waUri = SupportContactPrefs.whatsappUri(hotlineDisplay);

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
                  'المساعدة والتواصل',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'تعديل رقم الخط الساخن',
                onPressed: onEditHotline,
                icon: const Icon(Icons.edit_outlined, color: kPrimaryBlue, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'يسعدنا تواصلك معنا عبر الخط الساخن أو قنوات التواصل الاجتماعي.',
            style: TextStyle(color: kSecondaryText, fontSize: 13, height: 1.4),
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _SocialChip(
                icon: Icons.phone_in_talk_outlined,
                label: 'الخط الساخن',
                onTap: () => _open(context, telUri),
              ),
              _SocialChip(
                icon: Icons.chat_outlined,
                label: 'واتساب',
                onTap: () => _open(context, waUri),
              ),
              _SocialChip(
                icon: Icons.camera_alt_outlined,
                label: 'إنستغرام',
                onTap: () => _open(context, Uri.parse(kTipsInstagramUrl)),
              ),
              _SocialChip(
                icon: Icons.facebook_outlined,
                label: 'فيسبوك',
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
                hotlineDisplay,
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
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح الرابط')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح الرابط')),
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
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.right,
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
                        textAlign: TextAlign.right,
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
              textAlign: TextAlign.right,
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
                        textAlign: TextAlign.right,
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
            textAlign: TextAlign.right,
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
                textAlign: TextAlign.right,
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
                        textAlign: TextAlign.right,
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
                  textAlign: TextAlign.right,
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
