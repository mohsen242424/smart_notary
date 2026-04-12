// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get account => 'الحساب';

  @override
  String get accountPersonalTitle => 'الحساب الشخصي';

  @override
  String get accountSectionPersonalInfo => 'المعلومات الشخصية';

  @override
  String get accountSectionSecurity => 'الأمان';

  @override
  String get fieldName => 'الاسم';

  @override
  String get fieldNationalId => 'الرقم الوطني';

  @override
  String get fieldGender => 'الجنس';

  @override
  String get fieldBloodType => 'فصيلة الدم';

  @override
  String get fieldPhone => 'رقم الهاتف';

  @override
  String get fieldLinkedChildrenCount => 'عدد الأطفال المرتبطين';

  @override
  String childrenCountLabel(int count) {
    return '$count أطفال';
  }

  @override
  String get changePasswordTitle => 'تغيير كلمة السر';

  @override
  String get changePasswordSubtitle => 'تحديث كلمة المرور الخاصة بك';

  @override
  String get changePasswordCurrent => 'كلمة المرور الحالية';

  @override
  String get changePasswordNew => 'كلمة المرور الجديدة';

  @override
  String get changePasswordConfirm => 'تأكيد كلمة المرور الجديدة';

  @override
  String get validateEnterCurrentPassword => 'أدخل كلمة المرور الحالية';

  @override
  String get validateEnterNewPassword => 'أدخل كلمة المرور الجديدة';

  @override
  String get validatePasswordMin6 => 'الحد الأدنى 6 أحرف';

  @override
  String get validateConfirmPassword => 'أعد تأكيد كلمة المرور';

  @override
  String get validatePasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errorChangePasswordGeneric => 'حدث خطأ أثناء تغيير كلمة السر';

  @override
  String get saving => 'جاري الحفظ...';

  @override
  String get savePassword => 'حفظ كلمة المرور';

  @override
  String get editPhoneTitle => 'تعديل رقم الهاتف';

  @override
  String get phoneHintExample => 'مثال: 0791234567';

  @override
  String get validatePhoneDigits => 'أدخل رقماً صحيحاً (لا يقل عن 9 أرقام)';

  @override
  String get errorSavePhone => 'تعذر حفظ الرقم';

  @override
  String get save => 'حفظ';

  @override
  String get notAvailable => 'غير متوفر';

  @override
  String get userDefaultName => 'المستخدم';

  @override
  String get letterDefaultAvatar => 'م';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get helpCenter => 'مركز المساعدة';

  @override
  String get contactUs => 'تواصل معنا';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get appTitle => 'مناعة';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAppointments => 'المواعيد';

  @override
  String get navCertificate => 'الشهادة';

  @override
  String get navTips => 'نصائح';

  @override
  String get navAccount => 'الحساب';

  @override
  String get authInvalidNationalIdOrPassword =>
      'البريد المعتمد على الرقم الوطني أو كلمة المرور غير صحيحة';

  @override
  String get authInvalidNationalIdEmail =>
      'الرقم الوطني غير صالح بعد التحويل إلى بريد';

  @override
  String get authUserDisabled => 'تم تعطيل هذا الحساب';

  @override
  String get authNetworkFailed => 'تحقق من الاتصال بالإنترنت';

  @override
  String get authTooManyRequests => 'محاولات كثيرة، حاول لاحقاً';

  @override
  String get authNationalIdEmailInUse =>
      'هذا الرقم الوطني (البريد) مسجل مسبقاً';

  @override
  String get authWeakPassword => 'كلمة المرور ضعيفة';

  @override
  String authSignInUnknown(String code) {
    return 'تعذر تسجيل الدخول، حاول مرة أخرى ($code)';
  }

  @override
  String get authNationalIdRequired => 'الرجاء إدخال الرقم الوطني';

  @override
  String get authPasswordTooShort => 'كلمة المرور يجب أن تكون 6 أحرف أو أكثر';

  @override
  String get authNationalIdAlreadyRegistered => 'هذا الرقم الوطني مسجل مسبقاً';

  @override
  String get authSignUpFailed => 'تعذر إنشاء الحساب';

  @override
  String get authSignInCompleteFailed => 'تعذر إكمال تسجيل الدخول';

  @override
  String get authNoUserProfileInDatabase =>
      'لا يوجد ملف مستخدم مرتبط بهذا الحساب في قاعدة البيانات';

  @override
  String get authNoSignedInUser => 'لا يوجد مستخدم مسجل حالياً';

  @override
  String get authPhoneRequired => 'أدخل رقم الهاتف';

  @override
  String get authPhoneTooShort => 'رقم الهاتف قصير جداً';

  @override
  String get authUserDocumentNotFound => 'تعذر العثور على ملف المستخدم';

  @override
  String authSavePhoneFailed(String code) {
    return 'تعذر حفظ الرقم ($code)';
  }

  @override
  String get authNewPasswordTooShort =>
      'كلمة المرور الجديدة يجب أن تكون 6 أحرف أو أكثر';

  @override
  String get authWrongCurrentPassword => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get authRequiresRecentLogin =>
      'انتهت صلاحية الجلسة، سجّل الدخول مجدداً ثم أعد المحاولة';

  @override
  String authChangePasswordUnknown(String code) {
    return 'تعذر تغيير كلمة المرور، حاول مرة أخرى ($code)';
  }

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginNationalIdLabel => 'الرقم الوطني';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get validateEnterNationalId => 'أدخل الرقم الوطني';

  @override
  String get validateNationalIdShort => 'رقم وطني غير صحيح';

  @override
  String get validateEnterPassword => 'أدخل كلمة المرور';

  @override
  String get loginSubmitting => 'جاري الدخول...';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟';

  @override
  String get loginCreateAccount => 'إنشاء حساب';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع، حاول مرة أخرى';

  @override
  String get signupTitle => 'إنشاء حساب';

  @override
  String get signupDisplayNameOptional => 'الاسم (اختياري)';

  @override
  String get signupConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get validateReenterPassword => 'أعد إدخال كلمة المرور';

  @override
  String get signupSubmitting => 'جاري إنشاء الحساب...';

  @override
  String get signupButton => 'إنشاء حساب';

  @override
  String get signupHaveAccount => 'لديك حساب؟ تسجيل الدخول';

  @override
  String get startNavHelp => 'المساعدة';

  @override
  String get startNavEntry => 'الدخول';

  @override
  String get startNavCenters => 'المراكز الصحية';

  @override
  String get startDbConnecting => 'جاري الاتصال بقاعدة البيانات...';

  @override
  String get startDbError => 'حدث خطأ في الاتصال بقاعدة البيانات';

  @override
  String get startDbNoData => 'لا توجد بيانات حتى الآن';

  @override
  String startDbConnected(int count) {
    return 'متصل بقاعدة البيانات - السجلات: $count';
  }

  @override
  String get startSignupTypo => 'انشاء حساب';

  @override
  String get certificateTitle => 'الشهادة';

  @override
  String get pleaseSignIn => 'يرجى تسجيل الدخول';

  @override
  String get noChildrenLinked => 'لا يوجد أطفال مرتبطون بهذا الحساب';

  @override
  String get childFallbackName => 'طفل';

  @override
  String get viewVaccineCertificates => 'عرض شهادات التطعيم';

  @override
  String get homeLoadProfileError => 'تعذر تحميل الملف الشخصي';

  @override
  String get homeFamilyChildren => 'أطفال العائلة';

  @override
  String get homeWelcome => 'مرحباً';

  @override
  String get homeQuickHealthTips => 'نصائح صحية';

  @override
  String get homeQuickVaccineCert => 'شهادة التطعيم';

  @override
  String get homeQuickBookAppointment => 'حجز موعد';

  @override
  String get homeNoUpcomingVaccine => 'لا يوجد موعد تطعيم قادم';

  @override
  String homeReminderDaysLeft(String days, String name) {
    return 'تبقى $days على موعد تطعيم $name';
  }

  @override
  String homeReminderToday(String name) {
    return 'موعد تطعيم $name اليوم';
  }

  @override
  String homeReminderOverdue(String name, String late) {
    return 'موعد تطعيم $name متأخر $late';
  }

  @override
  String get homeOneDay => 'يوم واحد';

  @override
  String get homeStatusOverdue => 'متأخر';

  @override
  String get homeStatusUpcoming => 'قادم';

  @override
  String get homeStatusNone => 'لا يوجد';

  @override
  String get homeNextVaccine => 'التطعيم القادم';

  @override
  String get homeNoUpcomingApptShort => 'لا يوجد موعد قادم';

  @override
  String get homeScreenDemoCardTitle => 'بطاقة تجريبية';

  @override
  String get homeScreenDemoCardSubtitle =>
      'هذه صفحة منزلية مؤقتة بعد تسجيل الدخول. سنبني المحتوى الحقيقي لاحقاً.';

  @override
  String get homeScreenMockAlertTitle => 'تنبيه (وهمي)';

  @override
  String get homeScreenMockAlertSubtitle => 'لا توجد مواعيد اليوم.';

  @override
  String get vaccineDefaultName => 'مطعوم';

  @override
  String get ageUnknown => 'العمر غير متوفر';

  @override
  String get ageOneMonth => 'شهر واحد';

  @override
  String get ageOneYear => 'سنة واحدة';

  @override
  String get dateNone => 'لا يوجد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get bookAppointment => 'حجز موعد';

  @override
  String get childLabel => 'الطفل';

  @override
  String get calendarMonth => 'شهر';

  @override
  String get calendarTwoWeeks => 'أسبوعان';

  @override
  String get calendarWeek => 'أسبوع';

  @override
  String get appointmentsTitle => 'المواعيد';

  @override
  String get appointmentsFirestoreLimitHint =>
      'يُعرض حالياً مواعيد أول 10 أطفال مرتبطين بالحساب (حد Firestore).';

  @override
  String appointmentsDayHeader(int y, int m, int d) {
    return 'مواعيد $y/$m/$d';
  }

  @override
  String get appointmentsNoneThisDay => 'لا توجد مواعيد في هذا اليوم';

  @override
  String get appointmentDateUnknown => 'غير محدد';

  @override
  String appointmentStatusRaw(String date, String status) {
    return '$date — الحالة: $status';
  }

  @override
  String appointmentChildPrefix(String name) {
    return 'الطفل: $name';
  }

  @override
  String get vaccinesListEmpty => 'لا توجد مطاعيم في القائمة';

  @override
  String get fieldChild => 'الطفل';

  @override
  String get fieldVaccine => 'المطعوم';

  @override
  String get searchVaccineHint => 'بحث باسم المطعوم';

  @override
  String get fieldDate => 'التاريخ';

  @override
  String selectedVaccineLabel(String name) {
    return 'المطعوم: $name';
  }

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get bookVaccineAppointmentTitle => 'حجز موعد تطعيم';

  @override
  String get selectChildAndVaccineError => 'يرجى اختيار الطفل والمطعوم.';

  @override
  String get saveAppointmentError => 'تعذر حفظ الموعد. حاول مجدداً.';

  @override
  String get childDetailTabVaccines => 'التطعيمات';

  @override
  String get childDetailTabCertificates => 'الشهادات';

  @override
  String get childDetailTabAppointments => 'المواعيد';

  @override
  String get birthDateMissing => 'تاريخ الميلاد غير متوفر';

  @override
  String get birthDateRequiredHint =>
      'يجب إضافة تاريخ الميلاد لحساب جدول التطعيم';

  @override
  String get errorLoadingSchedule => 'حدث خطأ أثناء تحميل جدول التطعيم';

  @override
  String get noVaccinesRegistered => 'لا توجد تطعيمات مسجلة';

  @override
  String get groupOverdue => 'متأخرة';

  @override
  String get groupUpcoming => 'قادمة';

  @override
  String get groupCompleted => 'مكتملة';

  @override
  String get statCompleted => 'مكتملة';

  @override
  String get statOverdue => 'متأخرة';

  @override
  String get statUpcoming => 'قادمة';

  @override
  String get vaccineStatusTaken => 'مأخوذ';

  @override
  String get vaccineStatusOverdue => 'متأخر';

  @override
  String get vaccineStatusUpcoming => 'قادم';

  @override
  String monthTarget(int n) {
    return 'الشهر $n';
  }

  @override
  String get reportDelay => 'إبلاغ عن التأخير';

  @override
  String get postponeAppointment => 'تأجيل الموعد';

  @override
  String get vaccineScheduleDatePrefix => 'موعد المطعوم: ';

  @override
  String get vaccineCountdownPrefix => 'باقي: ';

  @override
  String get vaccineCountdownOverduePrefix => 'متأخر بـ: ';

  @override
  String get vaccineCountdownCompleted => 'مكتمل';

  @override
  String get vaccineCountdownDueToday => 'اليوم';

  @override
  String get vaccineUnitYearOne => 'سنة واحدة';

  @override
  String vaccineUnitYears(int count) {
    return '$count سنة';
  }

  @override
  String get vaccineUnitMonthOne => 'شهر واحد';

  @override
  String vaccineUnitMonths(int count) {
    return '$count شهراً';
  }

  @override
  String get vaccineUnitDayOne => 'يوم واحد';

  @override
  String vaccineUnitDays(int count) {
    return '$count يوماً';
  }

  @override
  String get vaccineBookDifferentAppointment => 'حجز موعد مختلف';

  @override
  String get vaccineDateGivenPrefix => 'تاريخ الإعطاء: ';

  @override
  String get noAppointmentsYet => 'لا توجد مواعيد حالياً';

  @override
  String get apptStatusCompleted => 'مكتمل';

  @override
  String get apptStatusCancelled => 'ملغى';

  @override
  String get apptStatusOverdue => 'متأخر';

  @override
  String get apptStatusPostponed => 'مؤجل';

  @override
  String get apptStatusUpcoming => 'قادم';

  @override
  String get apptStatusScheduled => 'مجدول';

  @override
  String get apptStatusMissed => 'فائت';

  @override
  String get appointmentsSelectChild => 'اختر الطفل';

  @override
  String get appointmentsSeedMissingBirth =>
      'أضف تاريخ ميلاد الطفل في ملفه لإنشاء جدول مواعيد التطعيم.';

  @override
  String get appointmentsSeeding => 'جاري تجهيز الجدول…';

  @override
  String get appointmentsHealthCenter => 'المركز الصحي';

  @override
  String get appointmentsViewLocation => 'عرض الموقع';

  @override
  String get appointmentsPreparationTitle => 'قبل الزيارة';

  @override
  String get appointmentsPreparationBody =>
      'لا تنسَ الهوية الطبية ودفتر التطعيم. إذا كان لدى الطفل حرارة، تواصل مع المركز أولاً.';

  @override
  String get appointmentsAddToCalendar => 'إضافة للتقويم';

  @override
  String get appointmentsChangeCenter => 'تغيير المركز';

  @override
  String get appointmentsDueToday => 'موعد اليوم';

  @override
  String appointmentsDueInDays(int days) {
    return 'باقي $days أيام';
  }

  @override
  String appointmentsOverdueDaysAgo(int days) {
    return 'متأخر $days يوماً';
  }

  @override
  String get appointmentsCalendarAdded => 'تمت الإضافة للتقويم';

  @override
  String get appointmentsCalendarError => 'تعذرت الإضافة للتقويم';

  @override
  String get appointmentsVaccineAlreadyBooked =>
      'هذا المطعوم له موعد مسبقاً لهذا الطفل.';

  @override
  String get appointmentsDigitalPass => 'تذكرة رقمية';

  @override
  String get apptDateLabel => 'تاريخ الموعد';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get ageUnderOneMonth => 'أقل من شهر';

  @override
  String get commonCompleted => 'مكتمل';

  @override
  String get certGraduationTitle => 'شهادة التطعيم';

  @override
  String get certAwaitingCompletion => 'في انتظار اكتمال التطعيمات';

  @override
  String get certNoQrYet => 'لا يوجد رمز QR بعد';

  @override
  String get certQrHint => 'سيظهر الرمز بعد اكتمال التطعيمات';

  @override
  String certDoseDate(String date) {
    return 'تاريخ الجرعة: $date';
  }

  @override
  String get accountTypeTitle => 'اختر نوع الحساب';

  @override
  String get accountTypeSubtitle => 'اختر النوع الأنسب لك قبل إنشاء الحساب';

  @override
  String get accountTypeFooterNote =>
      'يمكنك لاحقاً توسيع التطبيق لأنواع أخرى من الحسابات.';

  @override
  String get accountTypeParentTitle => 'الأم والطفل';

  @override
  String get accountTypeParentDesc =>
      'متابعة سجل المطاعيم الوطني، مراقبة مراحل النمو، وتلقي تنبيهات بمواعيد الجرعات القادمة لأطفالك.';

  @override
  String get accountTypeSchoolsTitle => 'المدارس';

  @override
  String get accountTypeSchoolsDesc =>
      'إدارة الشهادات الصحية المدرسية، توثيق الفحوصات الدورية للطلبة، والتأكد من استكمال مطاعيم الصف الأول والعاشر.';

  @override
  String get accountTypeUniTitle => 'الجامعات';

  @override
  String get accountTypeUniDesc =>
      'الحصول على شهادة الخلو من الأمراض السارية لغايات التسجيل، ومتابعة الملف الطبي للطلبة داخل العيادات الجامعية.';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get optionComingSoonSnackbar => 'سيتوفر هذا الخيار قريباً';

  @override
  String get continueLabel => 'المتابعة';

  @override
  String get couldNotOpenLink => 'تعذر فتح الرابط';

  @override
  String get faqTitle => 'الأسئلة الشائعة';

  @override
  String get helpSupportTitle => 'المساعدة والتواصل';

  @override
  String get helpSupportIntro =>
      'يسعدنا تواصلك معنا عبر الخط الساخن أو قنوات التواصل الاجتماعي.';

  @override
  String get labelHotline => 'الخط الساخن';

  @override
  String get labelWhatsapp => 'واتساب';

  @override
  String get labelInstagram => 'إنستغرام';

  @override
  String get labelFacebook => 'فيسبوك';

  @override
  String get healthCentersTitle => 'المراكز الصحية';

  @override
  String get healthLocationServicesOff =>
      'خدمة الموقع غير مفعّلة على الجهاز. يمكنك استخدام الخريطة والتمرير يدوياً.';

  @override
  String get healthLocationDenied =>
      'لم يُمنح إذن الموقع. الخريطة تظهر عمان؛ يمكنك تفعيل الموقع من إعدادات التطبيق لإظهار موقعك.';

  @override
  String get healthGuideTitle => 'دليل تطعيم الأطفال في المراكز الصحية';

  @override
  String get healthGuideIntro =>
      'هذه المعلومات مخصصة لقسم «الأمومة والطفولة» داخل المراكز الصحية، وهو القسم المسؤول عن المطاعيم.';

  @override
  String get helpPageTitle => 'المساعدة';

  @override
  String get helpWelcomeTitle => 'مرحباً بك في تطبيق مناعة';

  @override
  String get helpWelcomeBody =>
      'هنا تجد إجابات سريعة عن الاستخدام. يمكنك تحديث هذه النصوص لاحقاً من دون تغيير هيكل الصفحة.';

  @override
  String get helpLoginCardTitle => 'تسجيل الدخول وإنشاء حساب';

  @override
  String get helpLoginCardBody =>
      'استخدم الرقم الوطني وكلمة المرور في شاشة الدخول. إن لم يكن لديك حساب، اختر «إنشاء حساب» واتبع الخطوات.';

  @override
  String get helpChildrenCardTitle => 'الأطفال والمواعيد';

  @override
  String get helpChildrenCardBody =>
      'بعد تسجيل الدخول يمكنك متابعة أطفالك، حجز مواعيد التطعيم، وعرض الشهادات من التبويبات السفلية.';

  @override
  String get helpMapCardTitle => 'المراكز الصحية';

  @override
  String get helpMapCardBody =>
      'من تبويب «المراكز الصحية» في شريط البداية يمكنك الاطلاع على خريطة عمان ومعلومات مفيدة عن التطعيم في المراكز.';

  @override
  String get helpSupportCardTitle => 'تحتاج دعماً؟';

  @override
  String get helpSupportCardBody =>
      'للمسائل التقنية أو البيانات الطبية، تواصل مع الجهة المختصة أو المركز الصحي المعني.';

  @override
  String get tipsPageTitle => 'نصائح';

  @override
  String get tipsHeroTitle => 'دليل الوالدين لمطاعيم الطفل في الأردن';

  @override
  String get tipsHeroSubtitle =>
      'معلومات عامة وموثوقة؛ استشر دائماً الطاقم الطبي عند الشك.';
}
