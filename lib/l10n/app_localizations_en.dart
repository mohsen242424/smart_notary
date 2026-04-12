// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get account => 'Account';

  @override
  String get accountPersonalTitle => 'Personal account';

  @override
  String get accountSectionPersonalInfo => 'Personal information';

  @override
  String get accountSectionSecurity => 'Security';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldNationalId => 'National ID';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldBloodType => 'Blood type';

  @override
  String get fieldPhone => 'Phone number';

  @override
  String get fieldLinkedChildrenCount => 'Linked children';

  @override
  String childrenCountLabel(int count) {
    return '$count children';
  }

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordSubtitle => 'Update your account password';

  @override
  String get changePasswordCurrent => 'Current password';

  @override
  String get changePasswordNew => 'New password';

  @override
  String get changePasswordConfirm => 'Confirm new password';

  @override
  String get validateEnterCurrentPassword => 'Enter your current password';

  @override
  String get validateEnterNewPassword => 'Enter a new password';

  @override
  String get validatePasswordMin6 => 'Minimum 6 characters';

  @override
  String get validateConfirmPassword => 'Confirm the password again';

  @override
  String get validatePasswordsMismatch => 'Passwords do not match';

  @override
  String get errorChangePasswordGeneric => 'Could not change password';

  @override
  String get saving => 'Saving...';

  @override
  String get savePassword => 'Save password';

  @override
  String get editPhoneTitle => 'Edit phone number';

  @override
  String get phoneHintExample => 'e.g. 0791234567';

  @override
  String get validatePhoneDigits => 'Enter a valid number (at least 9 digits)';

  @override
  String get errorSavePhone => 'Could not save phone number';

  @override
  String get save => 'Save';

  @override
  String get notAvailable => 'Not available';

  @override
  String get userDefaultName => 'User';

  @override
  String get letterDefaultAvatar => 'M';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get logout => 'Logout';

  @override
  String get termsAndConditions => 'Terms and Conditions';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get aboutApp => 'About App';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageEnglish => 'English';

  @override
  String get appTitle => 'Manaa';

  @override
  String get navHome => 'Home';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navCertificate => 'Certificate';

  @override
  String get navTips => 'Tips';

  @override
  String get navAccount => 'Account';

  @override
  String get authInvalidNationalIdOrPassword =>
      'National ID or password is incorrect.';

  @override
  String get authInvalidNationalIdEmail =>
      'National ID is not valid for the email format used.';

  @override
  String get authUserDisabled => 'This account has been disabled.';

  @override
  String get authNetworkFailed => 'Check your internet connection.';

  @override
  String get authTooManyRequests => 'Too many attempts. Try again later.';

  @override
  String get authNationalIdEmailInUse =>
      'This national ID is already registered.';

  @override
  String get authWeakPassword => 'Password is too weak.';

  @override
  String authSignInUnknown(String code) {
    return 'Could not sign in. Try again ($code).';
  }

  @override
  String get authNationalIdRequired => 'Please enter your national ID.';

  @override
  String get authPasswordTooShort => 'Password must be at least 6 characters.';

  @override
  String get authNationalIdAlreadyRegistered =>
      'This national ID is already registered.';

  @override
  String get authSignUpFailed => 'Could not create account.';

  @override
  String get authSignInCompleteFailed => 'Could not complete sign-in.';

  @override
  String get authNoUserProfileInDatabase =>
      'No user profile linked to this account in the database.';

  @override
  String get authNoSignedInUser => 'No signed-in user.';

  @override
  String get authPhoneRequired => 'Enter phone number.';

  @override
  String get authPhoneTooShort => 'Phone number is too short.';

  @override
  String get authUserDocumentNotFound => 'Could not find user profile.';

  @override
  String authSavePhoneFailed(String code) {
    return 'Could not save number ($code).';
  }

  @override
  String get authNewPasswordTooShort =>
      'New password must be at least 6 characters.';

  @override
  String get authWrongCurrentPassword => 'Current password is incorrect.';

  @override
  String get authRequiresRecentLogin =>
      'Session expired. Sign in again and retry.';

  @override
  String authChangePasswordUnknown(String code) {
    return 'Could not change password. Try again ($code).';
  }

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginNationalIdLabel => 'National ID';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get validateEnterNationalId => 'Enter national ID';

  @override
  String get validateNationalIdShort => 'Invalid national ID';

  @override
  String get validateEnterPassword => 'Enter password';

  @override
  String get loginSubmitting => 'Signing in...';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreateAccount => 'Create account';

  @override
  String get unexpectedError => 'Something went wrong. Try again.';

  @override
  String get signupTitle => 'Create account';

  @override
  String get signupDisplayNameOptional => 'Name (optional)';

  @override
  String get signupConfirmPassword => 'Confirm password';

  @override
  String get validateReenterPassword => 'Re-enter password';

  @override
  String get signupSubmitting => 'Creating account...';

  @override
  String get signupButton => 'Create account';

  @override
  String get signupHaveAccount => 'Have an account? Sign in';

  @override
  String get startNavHelp => 'Help';

  @override
  String get startNavEntry => 'Entry';

  @override
  String get startNavCenters => 'Health centers';

  @override
  String get startDbConnecting => 'Connecting to database...';

  @override
  String get startDbError => 'Could not connect to database';

  @override
  String get startDbNoData => 'No data yet';

  @override
  String startDbConnected(int count) {
    return 'Connected — records: $count';
  }

  @override
  String get startSignupTypo => 'Create account';

  @override
  String get certificateTitle => 'Certificate';

  @override
  String get pleaseSignIn => 'Please sign in';

  @override
  String get noChildrenLinked => 'No children linked to this account';

  @override
  String get childFallbackName => 'Child';

  @override
  String get viewVaccineCertificates => 'View vaccination certificates';

  @override
  String get homeLoadProfileError => 'Could not load profile';

  @override
  String get homeFamilyChildren => 'Family children';

  @override
  String get homeWelcome => 'Welcome';

  @override
  String get homeQuickHealthTips => 'Health tips';

  @override
  String get homeQuickVaccineCert => 'Vaccination certificate';

  @override
  String get homeQuickBookAppointment => 'Book appointment';

  @override
  String get homeNoUpcomingVaccine => 'No upcoming vaccination appointment';

  @override
  String homeReminderDaysLeft(String days, String name) {
    return '$days left until vaccination appointment for $name';
  }

  @override
  String homeReminderToday(String name) {
    return 'Vaccination appointment for $name is today';
  }

  @override
  String homeReminderOverdue(String name, String late) {
    return 'Vaccination appointment for $name is late by $late';
  }

  @override
  String get homeOneDay => 'one day';

  @override
  String get homeStatusOverdue => 'Overdue';

  @override
  String get homeStatusUpcoming => 'Upcoming';

  @override
  String get homeStatusNone => 'None';

  @override
  String get homeNextVaccine => 'Next vaccination';

  @override
  String get homeNoUpcomingApptShort => 'No upcoming appointment';

  @override
  String get homeScreenDemoCardTitle => 'Demo card';

  @override
  String get homeScreenDemoCardSubtitle =>
      'Temporary home screen after sign-in. Real content will be added later.';

  @override
  String get homeScreenMockAlertTitle => 'Mock alert';

  @override
  String get homeScreenMockAlertSubtitle => 'No appointments today.';

  @override
  String get vaccineDefaultName => 'Vaccine';

  @override
  String get ageUnknown => 'Age unknown';

  @override
  String get ageOneMonth => 'One month';

  @override
  String get ageOneYear => 'One year';

  @override
  String get dateNone => 'None';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get bookAppointment => 'Book appointment';

  @override
  String get childLabel => 'Child';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarTwoWeeks => 'Two weeks';

  @override
  String get calendarWeek => 'Week';

  @override
  String get appointmentsTitle => 'Appointments';

  @override
  String get appointmentsFirestoreLimitHint =>
      'Showing appointments for the first 10 linked children (Firestore limit).';

  @override
  String appointmentsDayHeader(int y, int m, int d) {
    return 'Appointments $y/$m/$d';
  }

  @override
  String get appointmentsNoneThisDay => 'No appointments on this day';

  @override
  String get appointmentDateUnknown => 'Not set';

  @override
  String appointmentStatusRaw(String date, String status) {
    return '$date — Status: $status';
  }

  @override
  String appointmentChildPrefix(String name) {
    return 'Child: $name';
  }

  @override
  String get vaccinesListEmpty => 'No vaccines in list';

  @override
  String get fieldChild => 'Child';

  @override
  String get fieldVaccine => 'Vaccine';

  @override
  String get searchVaccineHint => 'Search vaccine name';

  @override
  String get fieldDate => 'Date';

  @override
  String selectedVaccineLabel(String name) {
    return 'Vaccine: $name';
  }

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get bookVaccineAppointmentTitle => 'Book vaccination appointment';

  @override
  String get selectChildAndVaccineError => 'Please select child and vaccine.';

  @override
  String get saveAppointmentError => 'Could not save appointment. Try again.';

  @override
  String get childDetailTabVaccines => 'Vaccinations';

  @override
  String get childDetailTabCertificates => 'Certificates';

  @override
  String get childDetailTabAppointments => 'Appointments';

  @override
  String get birthDateMissing => 'Birth date not available';

  @override
  String get birthDateRequiredHint =>
      'Add birth date to calculate the vaccination schedule';

  @override
  String get errorLoadingSchedule => 'Error loading vaccination schedule';

  @override
  String get noVaccinesRegistered => 'No vaccines registered';

  @override
  String get groupOverdue => 'Overdue';

  @override
  String get groupUpcoming => 'Upcoming';

  @override
  String get groupCompleted => 'Completed';

  @override
  String get statCompleted => 'Completed';

  @override
  String get statOverdue => 'Overdue';

  @override
  String get statUpcoming => 'Upcoming';

  @override
  String get vaccineStatusTaken => 'Taken';

  @override
  String get vaccineStatusOverdue => 'Overdue';

  @override
  String get vaccineStatusUpcoming => 'Upcoming';

  @override
  String monthTarget(int n) {
    return 'Month $n';
  }

  @override
  String get reportDelay => 'Report delay';

  @override
  String get postponeAppointment => 'Postpone appointment';

  @override
  String get vaccineScheduleDatePrefix => 'Vaccine due: ';

  @override
  String get vaccineCountdownPrefix => 'Remaining: ';

  @override
  String get vaccineCountdownOverduePrefix => 'Overdue by ';

  @override
  String get vaccineCountdownCompleted => 'Completed';

  @override
  String get vaccineCountdownDueToday => 'Due today';

  @override
  String get vaccineUnitYearOne => '1 year';

  @override
  String vaccineUnitYears(int count) {
    return '$count years';
  }

  @override
  String get vaccineUnitMonthOne => '1 month';

  @override
  String vaccineUnitMonths(int count) {
    return '$count months';
  }

  @override
  String get vaccineUnitDayOne => '1 day';

  @override
  String vaccineUnitDays(int count) {
    return '$count days';
  }

  @override
  String get vaccineBookDifferentAppointment => 'Book a different appointment';

  @override
  String get vaccineDateGivenPrefix => 'Date given: ';

  @override
  String get noAppointmentsYet => 'No appointments yet';

  @override
  String get apptStatusCompleted => 'Completed';

  @override
  String get apptStatusCancelled => 'Cancelled';

  @override
  String get apptStatusOverdue => 'Overdue';

  @override
  String get apptStatusPostponed => 'Postponed';

  @override
  String get apptStatusUpcoming => 'Upcoming';

  @override
  String get apptStatusScheduled => 'Scheduled';

  @override
  String get apptStatusMissed => 'Missed';

  @override
  String get appointmentsSelectChild => 'Select child';

  @override
  String get appointmentsSeedMissingBirth =>
      'Add the child\'s birth date in their profile to generate the vaccination schedule.';

  @override
  String get appointmentsSeeding => 'Preparing your schedule…';

  @override
  String get appointmentsHealthCenter => 'Health center';

  @override
  String get appointmentsViewLocation => 'View location';

  @override
  String get appointmentsPreparationTitle => 'Before you go';

  @override
  String get appointmentsPreparationBody =>
      'Bring the child\'s medical ID and vaccination booklet. If the child has a fever, contact the center first.';

  @override
  String get appointmentsAddToCalendar => 'Add to calendar';

  @override
  String get appointmentsChangeCenter => 'Change center';

  @override
  String get appointmentsDueToday => 'Due today';

  @override
  String appointmentsDueInDays(int days) {
    return 'Due in $days days';
  }

  @override
  String appointmentsOverdueDaysAgo(int days) {
    return 'Overdue by $days days';
  }

  @override
  String get appointmentsCalendarAdded => 'Added to calendar';

  @override
  String get appointmentsCalendarError => 'Could not add to calendar';

  @override
  String get appointmentsVaccineAlreadyBooked =>
      'This vaccine already has an appointment for this child.';

  @override
  String get appointmentsDigitalPass => 'Digital pass';

  @override
  String get apptDateLabel => 'Appointment date';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get ageUnderOneMonth => 'Under one month';

  @override
  String get commonCompleted => 'Completed';

  @override
  String get certGraduationTitle => 'Vaccination certificate';

  @override
  String get certAwaitingCompletion => 'Waiting for vaccinations to complete';

  @override
  String get certNoQrYet => 'No QR code yet';

  @override
  String get certQrHint =>
      'The code will appear after vaccinations are complete';

  @override
  String certDoseDate(String date) {
    return 'Dose date: $date';
  }

  @override
  String get accountTypeTitle => 'Choose account type';

  @override
  String get accountTypeSubtitle =>
      'Choose the type that fits you before creating an account';

  @override
  String get accountTypeFooterNote =>
      'You can later extend the app to more account types.';

  @override
  String get accountTypeParentTitle => 'Mother & child';

  @override
  String get accountTypeParentDesc =>
      'Track the national vaccination record, monitor growth stages, and get alerts for upcoming doses for your children.';

  @override
  String get accountTypeSchoolsTitle => 'Schools';

  @override
  String get accountTypeSchoolsDesc =>
      'Manage school health certificates, document student check-ups, and verify grade 1 & 10 vaccination completion.';

  @override
  String get accountTypeUniTitle => 'Universities';

  @override
  String get accountTypeUniDesc =>
      'Obtain communicable-disease clearance for registration and follow student health files at university clinics.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get optionComingSoonSnackbar => 'This option will be available soon';

  @override
  String get continueLabel => 'Continue';

  @override
  String get couldNotOpenLink => 'Could not open link';

  @override
  String get faqTitle => 'Common questions';

  @override
  String get helpSupportTitle => 'Help & contact';

  @override
  String get helpSupportIntro =>
      'We are happy to help via hotline or social channels.';

  @override
  String get labelHotline => 'Hotline';

  @override
  String get labelWhatsapp => 'WhatsApp';

  @override
  String get labelInstagram => 'Instagram';

  @override
  String get labelFacebook => 'Facebook';

  @override
  String get healthCentersTitle => 'Health centers';

  @override
  String get healthLocationServicesOff =>
      'Location services are disabled. You can still pan the map manually.';

  @override
  String get healthLocationDenied =>
      'Location permission was not granted. The map shows Amman; enable location in app settings to see your position.';

  @override
  String get healthGuideTitle => 'Child vaccination guide at health centers';

  @override
  String get healthGuideIntro =>
      'This information is for the Maternal & Child Health section in health centers, which handles vaccinations.';

  @override
  String get helpPageTitle => 'Help';

  @override
  String get helpWelcomeTitle => 'Welcome to Manaa';

  @override
  String get helpWelcomeBody =>
      'Here you will find quick answers about using the app. You can update this text later without changing the page structure.';

  @override
  String get helpLoginCardTitle => 'Sign in & create account';

  @override
  String get helpLoginCardBody =>
      'Use your national ID and password on the sign-in screen. If you do not have an account, choose “Create account” and follow the steps.';

  @override
  String get helpChildrenCardTitle => 'Children & appointments';

  @override
  String get helpChildrenCardBody =>
      'After signing in you can follow your children, book vaccination appointments, and view certificates from the bottom tabs.';

  @override
  String get helpMapCardTitle => 'Health centers';

  @override
  String get helpMapCardBody =>
      'From the Health centers tab in the start bar you can view an Amman map and useful vaccination information.';

  @override
  String get helpSupportCardTitle => 'Need support?';

  @override
  String get helpSupportCardBody =>
      'For technical or medical data issues, contact the responsible authority or the relevant health center.';

  @override
  String get tipsPageTitle => 'Tips';

  @override
  String get tipsHeroTitle => 'Parents’ guide to child vaccination in Jordan';

  @override
  String get tipsHeroSubtitle =>
      'General reliable information; always consult clinical staff if unsure.';
}
