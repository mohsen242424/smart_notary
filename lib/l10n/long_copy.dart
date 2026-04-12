import 'package:flutter/widgets.dart';

/// نصوص طويلة ثنائية اللغة (محتوى إرشادي) خارج ARB لتقليل حجم التوليد.
class LongCopy {
  LongCopy._();

  static String of(BuildContext context, String key) {
    final en = Localizations.localeOf(context).languageCode == 'en';
    final table = en ? _en : _ar;
    return table[key] ?? key;
  }

  static List<String> lines(BuildContext context, String key) =>
      of(context, key).split('\n').where((s) => s.isNotEmpty).toList();

  static const _ar = {
    'health_times_title': 'أوقات تقديم المطاعيم',
    'health_times_body':
        'تختلف مواعيد التطعيم قليلاً عن دوام المركز العام، لضمان جودة اللقاحات.\n'
        'الأيام: من الأحد إلى الأربعاء (غالباً ما يكون يوم الخميس مخصصاً للجرد أو الحالات الطارئة فقط في بعض المراكز).\n'
        'الساعات: من الساعة 8:30 صباحاً حتى الساعة 1:00 ظهراً (يُفضل الحضور مبكراً لأن بعض المطعومات تُفتح في «فيالات» جماعية وتحتاج عدداً معيناً من الأطفال).',
    'health_docs_title': 'الوثائق المطلوبة',
    'health_docs_body':
        'عند التوجه للمركز، يجب إحضار ما يلي لضمان تسجيل المطعوم في نظام «حكيم»:\n'
        '• كُتيب المطاعيم (الكرت الأخضر): الوثيقة الأهم لتسجيل الجرعة وتحديد موعد الجرعة القادمة.\n'
        '• الرقم الوطني للطفل (شهادة الميلاد) لتحديث بياناته على النظام الإلكتروني.\n'
        '• هوية ولي الأمر للتحقق من البيانات.',
    'health_cost_title': 'التكلفة والفئات المستهدفة',
    'health_cost_body':
        'مجانية بالكامل: المطاعيم ضمن «البرنامج الوطني للتطعيم» مجانية 100٪ لجميع الأطفال المتواجدين على أرض المملكة (الأردنيين وغير الأردنيين).\n'
        'مكان التطعيم: يتم التطعيم في أقرب مركز صحي لسكنك (شامل أو أولي)، ولا يشترط المركز الذي وُلد فيه الطفل.',
    'health_parents_title': 'نصائح للأهل',
    'health_parents_body':
        'الحالة الصحية: أخبري الممرضة إذا كان الطفل يعاني من حرارة مرتفعة (أكثر من 38.5 درجة) أو يأخذ مضاداً حيوياً قبل التطعيم.\n'
        'الأعراض الجانبية: من الطبيعي ظهور حرارة بسيطة أو تورم مكان الإبرة؛ استشيري الممرضة عن جرعة «الباراسيتامول» المناسبة لعمر ووزن طفلك.\n'
        'التأجيل: إذا فاتك موعد المطعوم لظرف ما، لا تنتظري الموعد القادم فقط، بل توجهي للمركز في أقرب وقت لتعديل الجدول.',
    'health_types_title': 'أنواع المراكز التي توفر المطعوم',
    'health_types_body':
        'ليس كل بناء طبي يقدم مطاعيم — تأكدي أن المركز هو:\n'
        '• مركز صحي شامل: متوفر دائماً.\n'
        '• مركز صحي أولي: متوفر دائماً.\n'
        '• المراكز الفرعية: يتوفر المطعوم في أيام محددة فقط في الأسبوع؛ يُفضل التأكد من المركز قبل الزيارة.',

    // ——— Tips (محتوى الدليل) ———
    'tips_s1_title': 'أولاً: لماذا المطاعيم؟',
    'tips_s1_subtitle': 'درع طفلك الحصين',
    'tips_s1_intro':
        'المطاعيم هي وسيلة آمنة وفعالة لحماية طفلك من أمراض خطيرة قد تؤدي إلى مضاعفات دائمة. تعمل المطاعيم على تحفيز جهاز المناعة لإنتاج أجسام مضادة تتعرف على الفيروسات والبكتيريا وتقتلها قبل أن تسبب المرض.',
    'tips_s1_b1': 'حماية الطفل من الإعاقات (مثل شلل الأطفال).',
    'tips_s1_b2': 'تقليل نسبة الوفيات الناتجة عن الأمراض المعدية.',
    'tips_s1_b3': 'حماية المجتمع ككل من خلال «مناعة القطيع».',
    'tips_s2_title': 'ثانياً: جدول المطاعيم الوطني الأردني',
    'tips_s2_intro':
        'يعتمد الأردن جدولاً دقيقاً يغطي أهم الأمراض. فيما يلي تفاصيل لكل مرحلة عمرية:',
    'tips_sch1_title': '1. عند الولادة (مباشرة)',
    'tips_sch1_body':
        'المطعوم: السل (BCG).\nيحمي من: التدرن الرئوي (السل).\nالأعراض الجانبية: ندبة صغيرة مكان الإبرة تظهر بعد أسابيع.',
    'tips_sch2_title': '2. عمر شهرين (الجرعة الأولى)',
    'tips_sch2_body':
        'المطاعيم: المطعوم السداسي (الديفتيريا، الكزاز، السعال الديكي، هيموفيلس أنفلونزا، الكبد الوبائي ب، شلل الأطفال غير المنشط) + شلل الأطفال الفموي.\nالأعراض الجانبية: ارتفاع بسيط في الحرارة، ألم واحمرار مكان الحقن، بكاء مستمر لفترة قصيرة.',
    'tips_sch3_title': '3. عمر 3 شهور (الجرعة الثانية)',
    'tips_sch3_body':
        'المطاعيم: المطعوم السداسي + شلل الأطفال الفموي.\nملاحظة: تكرار الجرعات ضروري لبناء مناعة كاملة.',
    'tips_sch4_title': '4. عمر 4 شهور (الجرعة الثالثة)',
    'tips_sch4_body': 'المطاعيم: المطعوم السداسي + شلل الأطفال الفموي.',
    'tips_sch5_title': '5. عمر 9 شهور',
    'tips_sch5_body':
        'المطعوم: مطعوم الحصبة المنفرد.\nالأعراض الجانبية: طفح جلدي خفيف بعد أسبوع، حرارة بسيطة.',
    'tips_sch6_title': '6. عمر سنة (12 شهر)',
    'tips_sch6_body':
        'المطعوم: MMR1 (الحصبة، النكاف، الحصبة الألمانية).\nالأعراض الجانبية: تورم الغدد تحت الأذن (نادر)، حرارة خفيفة.',
    'tips_sch7_title': '7. عمر 18 شهر (الجرعة المدعمة)',
    'tips_sch7_body':
        'المطاعيم: MMR2 + مطعوم الثلاثي (DTP) + شلل الأطفال الفموي.',
    'tips_s3_title': 'ثالثاً: ما هي مضار إهمال المطاعيم؟',
    'tips_s3_b1':
        'عودة الأمراض المنقرضة: إهمال التطعيم قد يؤدي لعودة شلل الأطفال أو الحصبة للظهور في المجتمع.',
    'tips_s3_b2':
        'مضاعفات خطيرة: الأمراض التي تحمي منها المطاعيم قد تسبب التهاب الدماغ، فقدان السمع، أو تلف الرئتين.',
    'tips_s3_b3':
        'العدوى الجماعية: الطفل غير المطعم قد ينقل العدوى للأطفال الأصغر سناً الذين لم يحصلوا على مطاعيمهم بعد.',
    'tips_s4_title': 'رابعاً: كيفية التعامل مع الأعراض الجانبية',
    'tips_s4_intro':
        'الأعراض الجانبية علامة على أن جسم الطفل يبني المناعة، وهي طبيعية وتزول خلال 48 ساعة تقريباً.',
    'tips_s4_b1':
        'الحرارة: استخدم خافض الحرارة (باراسيتامول) حسب استشارة الطبيب وبناءً على وزن الطفل.',
    'tips_s4_b2':
        'ألم مكان الحقن: ضع كمادات ماء فاتر (ليست باردة جداً) على مكان الحقن لتقليل التورم.',
    'tips_s4_b3':
        'الخمول: اسمح للطفل بالراحة وزيادة السوائل أو الرضاعة.',
    'tips_s5_title': 'خامساً: نصائح عامة للأهل',
    'tips_s5_b1':
        'الالتزام بالمواعيد: لا تؤخر الموعد إلا في حالات المرض الشديد (حرارة عالية جداً)، أما الرشح البسيط فلا يمنع التطعيم.',
    'tips_s5_b2':
        'إحضار الكرت الصحي: اصطحب «كرت المطعوم» الورقي لتوثيقه، وتأكد من تحديثه في التطبيق.',
    'tips_s5_b3':
        'هدئ طفلك: الرضاعة الطبيعية أو حمل الطفل بعد التطعيم مباشرة يساعده على الهدوء وتقليل التوتر.',
    'tips_faq1_q':
        'هل يمكن تطعيم طفلي إذا كان يعاني من رشح أو ارتفاع بسيط في الحرارة؟',
    'tips_faq1_a':
        'نعم، طبعاً. الرشح البسيط، الإسهال الخفيف، أو الارتفاع الطفيف في درجات الحرارة لا يمنع التطعيم. فقط في حالات المرض الشديد أو الحرارة العالية جداً يُفضل استشارة الطبيب لتأجيل الموعد بضعة أيام.',
    'tips_faq2_q': 'ماذا أفعل إذا فاتني موعد المطعوم المحدد؟',
    'tips_faq2_a':
        'لا داعي للقلق، لكن لا تتأخر أكثر. التوجه لأقرب مركز صحي فور تذكرك هو الحل الأمثل. نظام التطعيم في الأردن مرن، والممرض/ة سيقوم بتعديل الجدول لضمان حصول طفلك على الجرعات الفائتة بأمان. (تذكر تحديث الموعد في تطبيق مناعة!)',
    'tips_faq3_q': 'هل المطاعيم تسبب التوحد؟',
    'tips_faq3_a':
        'هذه إشاعة غير صحيحة تماماً. أثبتت الدراسات العالمية الواسعة والموثقة لسنوات طويلة أنه لا توجد أي علاقة بين المطاعيم ومرض التوحد. المطاعيم تخضع لاختبارات أمان صارمة جداً قبل اعتمادها من وزارة الصحة ومنظمة الصحة العالمية.',
    'tips_faq4_q': 'لماذا يحتاج طفلي لأكثر من جرعة لنفس المطعوم؟',
    'tips_faq4_a':
        'الجسم يحتاج أحياناً لـ «جرعات مدعمة» لبناء مناعة قوية وطويلة الأمد. الجرعة الأولى تبدأ ببناء الحماية، والجرعات التالية تتأكد من أن جهاز المناعة «تذكر» الفيروس وأصبح مستعداً لمحاربته لسنوات طويلة.',
    'tips_faq5_q':
        'هل يمكن إعطاء خافض حرارة للطفل «قبل» المطعوم لتجنب الحرارة؟',
    'tips_faq5_a':
        'لا يُنصح بذلك. يفضل إعطاء خافض الحرارة (مثل الباراسيتامول) بعد المطعوم فقط إذا ارتفعت حرارة الطفل فعلياً أو شعر بالألم، وذلك لضمان أن جهاز المناعة يتفاعل مع المطعوم بأفضل صورة ممكنة.',
    'tips_faq6_q':
        'لماذا يُعطى مطعوم شلل الأطفال «نقطاً في الفم» وأحياناً «إبرة»؟',
    'tips_faq6_a':
        'في الأردن، نستخدم النوعين لضمان حماية مزدوجة. النقط (الفموي) تحمي الأمعاء وتمنع انتشار الفيروس في البيئة، بينما الإبرة (العضلي) تعطي مناعة قوية جداً في الدم. هذا المزيج هو ما جعل الأردن خالياً من شلل الأطفال لسنوات طويلة.',
    'tips_faq7_q':
        'هل المطاعيم في المراكز الصحية الحكومية تختلف عن العيادات الخاصة؟',
    'tips_faq7_a':
        'إطلاقاً. البرنامج الوطني للتطعيم في الأردن يوفر أفضل وأنقى أنواع المطاعيم العالمية في جميع المراكز الصحية الحكومية مجاناً لجميع الأطفال المقيمين على أرض المملكة بغض النظر عن جنسيتهم.',
  };

  static const _en = {
    'health_times_title': 'Vaccination clinic hours',
    'health_times_body':
        'Immunization times may differ slightly from general clinic hours to ensure vaccine quality.\n'
        'Days: usually Sunday–Wednesday (Thursday may be reserved for inventory or emergencies at some centers).\n'
        'Hours: typically 8:30 am–1:00 pm (arrive early; some vaccines are opened in multi-dose vials and need a minimum number of children).',
    'health_docs_title': 'Required documents',
    'health_docs_body':
        'When visiting the center, bring the following so the dose can be registered in Hakeem:\n'
        '• Vaccination booklet (green card): the key document to record the dose and the next appointment.\n'
        '• Child’s national number (birth certificate) to update electronic records.\n'
        '• Parent/guardian ID for verification.',
    'health_cost_title': 'Cost & eligibility',
    'health_cost_body':
        'Fully free: vaccines under the National Immunization Program are 100% free for all children residing in Jordan (Jordanian and non‑Jordanian).\n'
        'Where: vaccination is provided at the nearest comprehensive or primary health center to your residence; it does not have to be the center where the child was born.',
    'health_parents_title': 'Tips for parents',
    'health_parents_body':
        'Health status: tell the nurse if the child has high fever (>38.5°C) or is on antibiotics before vaccination.\n'
        'Side effects: mild fever or injection-site swelling is common; ask the nurse about an appropriate paracetamol dose for age/weight.\n'
        'If you miss a dose: do not only wait for the next slot—visit the center as soon as possible to adjust the schedule.',
    'health_types_title': 'Which centers give vaccines?',
    'health_types_body':
        'Not every facility provides immunizations. Confirm the site is:\n'
        '• Comprehensive health center: vaccines routinely available.\n'
        '• Primary health center: vaccines routinely available.\n'
        '• Sub-centers: vaccines only on specific weekdays; call ahead before visiting.',

    'tips_s1_title': 'First: Why vaccines?',
    'tips_s1_subtitle': 'Your child’s protective shield',
    'tips_s1_intro':
        'Vaccines are a safe, effective way to protect your child from serious diseases and long-term complications. They train the immune system to make antibodies that recognize and stop germs before they cause illness.',
    'tips_s1_b1': 'Prevent disabilities (such as polio).',
    'tips_s1_b2': 'Reduce deaths from infectious diseases.',
    'tips_s1_b3': 'Protect the whole community through herd immunity.',
    'tips_s2_title': 'Second: Jordan’s national schedule',
    'tips_s2_intro':
        'Jordan follows a precise schedule covering major diseases. Below is a practical overview by age:',
    'tips_sch1_title': '1. At birth (immediately)',
    'tips_sch1_body':
        'Vaccine: BCG (tuberculosis).\nProtects against: pulmonary TB.\nSide effects: small scar at the injection site after some weeks.',
    'tips_sch2_title': '2. Two months (first visit)',
    'tips_sch2_body':
        'Vaccines: hexavalent (diphtheria, tetanus, pertussis, Hib, hepatitis B, inactivated polio) + oral polio.\nSide effects: mild fever, sore/red injection site, brief crying.',
    'tips_sch3_title': '3. Three months (second visit)',
    'tips_sch3_body':
        'Vaccines: hexavalent + oral polio.\nNote: repeated doses are needed to build full immunity.',
    'tips_sch4_title': '4. Four months (third visit)',
    'tips_sch4_body': 'Vaccines: hexavalent + oral polio.',
    'tips_sch5_title': '5. Nine months',
    'tips_sch5_body':
        'Vaccine: measles (single antigen).\nSide effects: mild rash after ~1 week, low fever.',
    'tips_sch6_title': '6. Twelve months',
    'tips_sch6_body':
        'Vaccine: MMR1 (measles, mumps, rubella).\nSide effects: mild swelling under the ears (rare), slight fever.',
    'tips_sch7_title': '7. Eighteen months (booster)',
    'tips_sch7_body': 'Vaccines: MMR2 + DTP booster + oral polio.',
    'tips_s3_title': 'Third: Risks of missing vaccines',
    'tips_s3_b1':
        'Diseases can return: gaps in vaccination may allow diseases like polio or measles to reappear.',
    'tips_s3_b2':
        'Severe complications: vaccine-preventable illnesses can cause brain inflammation, hearing loss, or lung damage.',
    'tips_s3_b3':
        'Spread to others: an unvaccinated child can infect younger infants who are not yet fully protected.',
    'tips_s4_title': 'Fourth: Managing side effects',
    'tips_s4_intro':
        'Mild side effects often mean the immune system is responding. They usually resolve within about 48 hours.',
    'tips_s4_b1':
        'Fever: use paracetamol as advised by your clinician based on your child’s weight.',
    'tips_s4_b2':
        'Sore leg/arm: lukewarm compresses on the injection site can reduce swelling.',
    'tips_s4_b3':
        'Irritability: allow rest and offer more fluids or breastfeeding.',
    'tips_s5_title': 'Fifth: General tips for parents',
    'tips_s5_b1':
        'Keep appointments: only postpone for significant illness (very high fever); a mild cold usually is not a reason to delay.',
    'tips_s5_b2':
        'Bring the paper card: carry the vaccination booklet; keep the app record updated too.',
    'tips_s5_b3':
        'Comfort your child: breastfeeding or holding the baby right after the shot can reduce stress.',
    'tips_faq1_q':
        'Can my child be vaccinated with a runny nose or slight fever?',
    'tips_faq1_a':
        'Usually yes. A mild cold, loose stools, or low-grade fever generally do not contraindicate vaccination. For severe illness or very high fever, ask your clinician about a short delay.',
    'tips_faq2_q': 'What if I miss a scheduled dose?',
    'tips_faq2_a':
        'Don’t worry—but don’t wait too long. Visit the nearest health center as soon as you remember. Jordan’s program is flexible, and staff will adjust the schedule safely. Update the appointment in the Manaa app too!',
    'tips_faq3_q': 'Do vaccines cause autism?',
    'tips_faq3_a':
        'No—this myth is false. Extensive global research shows no link between vaccines and autism. Vaccines undergo rigorous safety review before approval by the Ministry of Health and WHO.',
    'tips_faq4_q': 'Why does my child need multiple doses?',
    'tips_faq4_a':
        'Boosters help build strong, long-lasting immunity. The first priming doses start protection; later doses help the immune system “remember” the germ for years.',
    'tips_faq5_q': 'Should I give fever medicine before the shot?',
    'tips_faq5_a':
        'Not routinely. Prefer treating fever after vaccination if it actually occurs, so the immune response is not blunted unnecessarily—follow your clinician’s advice.',
    'tips_faq6_q': 'Why oral polio drops sometimes and injections other times?',
    'tips_faq6_a':
        'Jordan uses both for layered protection: oral polio helps gut immunity and reduces spread, while the injectable form gives strong blood-borne protection. This approach has kept polio away for many years.',
    'tips_faq7_q':
        'Are government-center vaccines different from private clinics?',
    'tips_faq7_a':
        'No. The national program provides high-quality vaccines free of charge at public health centers for all children residing in Jordan, regardless of nationality.',
  };
}
