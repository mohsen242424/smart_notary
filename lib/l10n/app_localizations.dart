import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal account'**
  String get accountPersonalTitle;

  /// No description provided for @accountSectionPersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get accountSectionPersonalInfo;

  /// No description provided for @accountSectionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get accountSectionSecurity;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get fieldNationalId;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldBloodType.
  ///
  /// In en, this message translates to:
  /// **'Blood type'**
  String get fieldBloodType;

  /// No description provided for @fieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get fieldPhone;

  /// No description provided for @fieldLinkedChildrenCount.
  ///
  /// In en, this message translates to:
  /// **'Linked children'**
  String get fieldLinkedChildrenCount;

  /// No description provided for @childrenCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} children'**
  String childrenCountLabel(int count);

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get changePasswordSubtitle;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNew;

  /// No description provided for @changePasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirm;

  /// No description provided for @validateEnterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get validateEnterCurrentPassword;

  /// No description provided for @validateEnterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password'**
  String get validateEnterNewPassword;

  /// No description provided for @validatePasswordMin6.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get validatePasswordMin6;

  /// No description provided for @validateConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm the password again'**
  String get validateConfirmPassword;

  /// No description provided for @validatePasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validatePasswordsMismatch;

  /// No description provided for @errorChangePasswordGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not change password'**
  String get errorChangePasswordGeneric;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @editPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit phone number'**
  String get editPhoneTitle;

  /// No description provided for @phoneHintExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0791234567'**
  String get phoneHintExample;

  /// No description provided for @validatePhoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number (at least 9 digits)'**
  String get validatePhoneDigits;

  /// No description provided for @errorSavePhone.
  ///
  /// In en, this message translates to:
  /// **'Could not save phone number'**
  String get errorSavePhone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @userDefaultName.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userDefaultName;

  /// No description provided for @letterDefaultAvatar.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get letterDefaultAvatar;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Manaa'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get navCertificate;

  /// No description provided for @navTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get navTips;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @authInvalidNationalIdOrPassword.
  ///
  /// In en, this message translates to:
  /// **'National ID or password is incorrect.'**
  String get authInvalidNationalIdOrPassword;

  /// No description provided for @authInvalidNationalIdEmail.
  ///
  /// In en, this message translates to:
  /// **'National ID is not valid for the email format used.'**
  String get authInvalidNationalIdEmail;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authUserDisabled;

  /// No description provided for @authNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get authNetworkFailed;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get authTooManyRequests;

  /// No description provided for @authNationalIdEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This national ID is already registered.'**
  String get authNationalIdEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak.'**
  String get authWeakPassword;

  /// No description provided for @authSignInUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Try again ({code}).'**
  String authSignInUnknown(String code);

  /// No description provided for @authNationalIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your national ID.'**
  String get authNationalIdRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authNationalIdAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This national ID is already registered.'**
  String get authNationalIdAlreadyRegistered;

  /// No description provided for @authSignUpFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create account.'**
  String get authSignUpFailed;

  /// No description provided for @authSignInCompleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete sign-in.'**
  String get authSignInCompleteFailed;

  /// No description provided for @authNoUserProfileInDatabase.
  ///
  /// In en, this message translates to:
  /// **'No user profile linked to this account in the database.'**
  String get authNoUserProfileInDatabase;

  /// No description provided for @authNoSignedInUser.
  ///
  /// In en, this message translates to:
  /// **'No signed-in user.'**
  String get authNoSignedInUser;

  /// No description provided for @authPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number.'**
  String get authPhoneRequired;

  /// No description provided for @authPhoneTooShort.
  ///
  /// In en, this message translates to:
  /// **'Phone number is too short.'**
  String get authPhoneTooShort;

  /// No description provided for @authUserDocumentNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not find user profile.'**
  String get authUserDocumentNotFound;

  /// No description provided for @authSavePhoneFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save number ({code}).'**
  String authSavePhoneFailed(String code);

  /// No description provided for @authNewPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 6 characters.'**
  String get authNewPasswordTooShort;

  /// No description provided for @authWrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get authWrongCurrentPassword;

  /// No description provided for @authRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again and retry.'**
  String get authRequiresRecentLogin;

  /// No description provided for @authChangePasswordUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not change password. Try again ({code}).'**
  String authChangePasswordUnknown(String code);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginNationalIdLabel.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get loginNationalIdLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @validateEnterNationalId.
  ///
  /// In en, this message translates to:
  /// **'Enter national ID'**
  String get validateEnterNationalId;

  /// No description provided for @validateNationalIdShort.
  ///
  /// In en, this message translates to:
  /// **'Invalid national ID'**
  String get validateNationalIdShort;

  /// No description provided for @validateEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get validateEnterPassword;

  /// No description provided for @loginSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get loginSubmitting;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get loginCreateAccount;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get unexpectedError;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signupTitle;

  /// No description provided for @signupDisplayNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get signupDisplayNameOptional;

  /// No description provided for @signupConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get signupConfirmPassword;

  /// No description provided for @validateReenterPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get validateReenterPassword;

  /// No description provided for @signupSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Creating account...'**
  String get signupSubmitting;

  /// No description provided for @signupButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signupButton;

  /// No description provided for @signupHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in'**
  String get signupHaveAccount;

  /// No description provided for @startNavHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get startNavHelp;

  /// No description provided for @startNavEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get startNavEntry;

  /// No description provided for @startNavCenters.
  ///
  /// In en, this message translates to:
  /// **'Health centers'**
  String get startNavCenters;

  /// No description provided for @startDbConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to database...'**
  String get startDbConnecting;

  /// No description provided for @startDbError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to database'**
  String get startDbError;

  /// No description provided for @startDbNoData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get startDbNoData;

  /// No description provided for @startDbConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected — records: {count}'**
  String startDbConnected(int count);

  /// No description provided for @startSignupTypo.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get startSignupTypo;

  /// No description provided for @certificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certificateTitle;

  /// No description provided for @pleaseSignIn.
  ///
  /// In en, this message translates to:
  /// **'Please sign in'**
  String get pleaseSignIn;

  /// No description provided for @noChildrenLinked.
  ///
  /// In en, this message translates to:
  /// **'No children linked to this account'**
  String get noChildrenLinked;

  /// No description provided for @childFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get childFallbackName;

  /// No description provided for @viewVaccineCertificates.
  ///
  /// In en, this message translates to:
  /// **'View vaccination certificates'**
  String get viewVaccineCertificates;

  /// No description provided for @homeLoadProfileError.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile'**
  String get homeLoadProfileError;

  /// No description provided for @homeFamilyChildren.
  ///
  /// In en, this message translates to:
  /// **'Family children'**
  String get homeFamilyChildren;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcome;

  /// No description provided for @homeQuickHealthTips.
  ///
  /// In en, this message translates to:
  /// **'Health tips'**
  String get homeQuickHealthTips;

  /// No description provided for @homeQuickVaccineCert.
  ///
  /// In en, this message translates to:
  /// **'Vaccination certificate'**
  String get homeQuickVaccineCert;

  /// No description provided for @homeQuickBookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get homeQuickBookAppointment;

  /// No description provided for @homeNoUpcomingVaccine.
  ///
  /// In en, this message translates to:
  /// **'No upcoming vaccination appointment'**
  String get homeNoUpcomingVaccine;

  /// No description provided for @homeReminderDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} left until vaccination appointment for {name}'**
  String homeReminderDaysLeft(String days, String name);

  /// No description provided for @homeReminderToday.
  ///
  /// In en, this message translates to:
  /// **'Vaccination appointment for {name} is today'**
  String homeReminderToday(String name);

  /// No description provided for @homeReminderOverdue.
  ///
  /// In en, this message translates to:
  /// **'Vaccination appointment for {name} is late by {late}'**
  String homeReminderOverdue(String name, String late);

  /// No description provided for @homeOneDay.
  ///
  /// In en, this message translates to:
  /// **'one day'**
  String get homeOneDay;

  /// No description provided for @homeStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get homeStatusOverdue;

  /// No description provided for @homeStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get homeStatusUpcoming;

  /// No description provided for @homeStatusNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get homeStatusNone;

  /// No description provided for @homeNextVaccine.
  ///
  /// In en, this message translates to:
  /// **'Next vaccination'**
  String get homeNextVaccine;

  /// No description provided for @homeNoUpcomingApptShort.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointment'**
  String get homeNoUpcomingApptShort;

  /// No description provided for @homeScreenDemoCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo card'**
  String get homeScreenDemoCardTitle;

  /// No description provided for @homeScreenDemoCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Temporary home screen after sign-in. Real content will be added later.'**
  String get homeScreenDemoCardSubtitle;

  /// No description provided for @homeScreenMockAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock alert'**
  String get homeScreenMockAlertTitle;

  /// No description provided for @homeScreenMockAlertSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No appointments today.'**
  String get homeScreenMockAlertSubtitle;

  /// No description provided for @vaccineDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get vaccineDefaultName;

  /// No description provided for @ageUnknown.
  ///
  /// In en, this message translates to:
  /// **'Age unknown'**
  String get ageUnknown;

  /// No description provided for @ageOneMonth.
  ///
  /// In en, this message translates to:
  /// **'One month'**
  String get ageOneMonth;

  /// No description provided for @ageOneYear.
  ///
  /// In en, this message translates to:
  /// **'One year'**
  String get ageOneYear;

  /// No description provided for @dateNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dateNone;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get bookAppointment;

  /// No description provided for @childLabel.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get childLabel;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'Two weeks'**
  String get calendarTwoWeeks;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @appointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsTitle;

  /// No description provided for @appointmentsFirestoreLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Showing appointments for the first 10 linked children (Firestore limit).'**
  String get appointmentsFirestoreLimitHint;

  /// No description provided for @appointmentsDayHeader.
  ///
  /// In en, this message translates to:
  /// **'Appointments {y}/{m}/{d}'**
  String appointmentsDayHeader(int y, int m, int d);

  /// No description provided for @appointmentsNoneThisDay.
  ///
  /// In en, this message translates to:
  /// **'No appointments on this day'**
  String get appointmentsNoneThisDay;

  /// No description provided for @appointmentDateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get appointmentDateUnknown;

  /// No description provided for @appointmentStatusRaw.
  ///
  /// In en, this message translates to:
  /// **'{date} — Status: {status}'**
  String appointmentStatusRaw(String date, String status);

  /// No description provided for @appointmentChildPrefix.
  ///
  /// In en, this message translates to:
  /// **'Child: {name}'**
  String appointmentChildPrefix(String name);

  /// No description provided for @vaccinesListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vaccines in list'**
  String get vaccinesListEmpty;

  /// No description provided for @fieldChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get fieldChild;

  /// No description provided for @fieldVaccine.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get fieldVaccine;

  /// No description provided for @searchVaccineHint.
  ///
  /// In en, this message translates to:
  /// **'Search vaccine name'**
  String get searchVaccineHint;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @selectedVaccineLabel.
  ///
  /// In en, this message translates to:
  /// **'Vaccine: {name}'**
  String selectedVaccineLabel(String name);

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @bookVaccineAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Book vaccination appointment'**
  String get bookVaccineAppointmentTitle;

  /// No description provided for @selectChildAndVaccineError.
  ///
  /// In en, this message translates to:
  /// **'Please select child and vaccine.'**
  String get selectChildAndVaccineError;

  /// No description provided for @saveAppointmentError.
  ///
  /// In en, this message translates to:
  /// **'Could not save appointment. Try again.'**
  String get saveAppointmentError;

  /// No description provided for @childDetailTabVaccines.
  ///
  /// In en, this message translates to:
  /// **'Vaccinations'**
  String get childDetailTabVaccines;

  /// No description provided for @childDetailTabCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get childDetailTabCertificates;

  /// No description provided for @childDetailTabAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get childDetailTabAppointments;

  /// No description provided for @birthDateMissing.
  ///
  /// In en, this message translates to:
  /// **'Birth date not available'**
  String get birthDateMissing;

  /// No description provided for @birthDateRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Add birth date to calculate the vaccination schedule'**
  String get birthDateRequiredHint;

  /// No description provided for @errorLoadingSchedule.
  ///
  /// In en, this message translates to:
  /// **'Error loading vaccination schedule'**
  String get errorLoadingSchedule;

  /// No description provided for @noVaccinesRegistered.
  ///
  /// In en, this message translates to:
  /// **'No vaccines registered'**
  String get noVaccinesRegistered;

  /// No description provided for @groupOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get groupOverdue;

  /// No description provided for @groupUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get groupUpcoming;

  /// No description provided for @groupCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get groupCompleted;

  /// No description provided for @statCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statCompleted;

  /// No description provided for @statOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statOverdue;

  /// No description provided for @statUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statUpcoming;

  /// No description provided for @vaccineStatusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get vaccineStatusTaken;

  /// No description provided for @vaccineStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get vaccineStatusOverdue;

  /// No description provided for @vaccineStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get vaccineStatusUpcoming;

  /// No description provided for @monthTarget.
  ///
  /// In en, this message translates to:
  /// **'Month {n}'**
  String monthTarget(int n);

  /// No description provided for @reportDelay.
  ///
  /// In en, this message translates to:
  /// **'Report delay'**
  String get reportDelay;

  /// No description provided for @postponeAppointment.
  ///
  /// In en, this message translates to:
  /// **'Postpone appointment'**
  String get postponeAppointment;

  /// No description provided for @vaccineScheduleDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'Vaccine due: '**
  String get vaccineScheduleDatePrefix;

  /// No description provided for @vaccineCountdownPrefix.
  ///
  /// In en, this message translates to:
  /// **'Remaining: '**
  String get vaccineCountdownPrefix;

  /// No description provided for @vaccineCountdownOverduePrefix.
  ///
  /// In en, this message translates to:
  /// **'Overdue by '**
  String get vaccineCountdownOverduePrefix;

  /// No description provided for @vaccineCountdownCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get vaccineCountdownCompleted;

  /// No description provided for @vaccineCountdownDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get vaccineCountdownDueToday;

  /// No description provided for @vaccineUnitYearOne.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get vaccineUnitYearOne;

  /// No description provided for @vaccineUnitYears.
  ///
  /// In en, this message translates to:
  /// **'{count} years'**
  String vaccineUnitYears(int count);

  /// No description provided for @vaccineUnitMonthOne.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get vaccineUnitMonthOne;

  /// No description provided for @vaccineUnitMonths.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String vaccineUnitMonths(int count);

  /// No description provided for @vaccineUnitDayOne.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get vaccineUnitDayOne;

  /// No description provided for @vaccineUnitDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String vaccineUnitDays(int count);

  /// No description provided for @vaccineBookDifferentAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book a different appointment'**
  String get vaccineBookDifferentAppointment;

  /// No description provided for @vaccineDateGivenPrefix.
  ///
  /// In en, this message translates to:
  /// **'Date given: '**
  String get vaccineDateGivenPrefix;

  /// No description provided for @noAppointmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet'**
  String get noAppointmentsYet;

  /// No description provided for @apptStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get apptStatusCompleted;

  /// No description provided for @apptStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get apptStatusCancelled;

  /// No description provided for @apptStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get apptStatusOverdue;

  /// No description provided for @apptStatusPostponed.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get apptStatusPostponed;

  /// No description provided for @apptStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get apptStatusUpcoming;

  /// No description provided for @apptStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get apptStatusScheduled;

  /// No description provided for @apptStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get apptStatusMissed;

  /// No description provided for @appointmentsSelectChild.
  ///
  /// In en, this message translates to:
  /// **'Select child'**
  String get appointmentsSelectChild;

  /// No description provided for @appointmentsSeedMissingBirth.
  ///
  /// In en, this message translates to:
  /// **'Add the child\'s birth date in their profile to generate the vaccination schedule.'**
  String get appointmentsSeedMissingBirth;

  /// No description provided for @appointmentsSeeding.
  ///
  /// In en, this message translates to:
  /// **'Preparing your schedule…'**
  String get appointmentsSeeding;

  /// No description provided for @appointmentsHealthCenter.
  ///
  /// In en, this message translates to:
  /// **'Health center'**
  String get appointmentsHealthCenter;

  /// No description provided for @appointmentsViewLocation.
  ///
  /// In en, this message translates to:
  /// **'View location'**
  String get appointmentsViewLocation;

  /// No description provided for @appointmentsPreparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get appointmentsPreparationTitle;

  /// No description provided for @appointmentsPreparationBody.
  ///
  /// In en, this message translates to:
  /// **'Bring the child\'s medical ID and vaccination booklet. If the child has a fever, contact the center first.'**
  String get appointmentsPreparationBody;

  /// No description provided for @appointmentsAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get appointmentsAddToCalendar;

  /// No description provided for @appointmentsChangeCenter.
  ///
  /// In en, this message translates to:
  /// **'Change center'**
  String get appointmentsChangeCenter;

  /// No description provided for @appointmentsDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get appointmentsDueToday;

  /// No description provided for @appointmentsDueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days'**
  String appointmentsDueInDays(int days);

  /// No description provided for @appointmentsOverdueDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {days} days'**
  String appointmentsOverdueDaysAgo(int days);

  /// No description provided for @appointmentsCalendarAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to calendar'**
  String get appointmentsCalendarAdded;

  /// No description provided for @appointmentsCalendarError.
  ///
  /// In en, this message translates to:
  /// **'Could not add to calendar'**
  String get appointmentsCalendarError;

  /// No description provided for @appointmentsVaccineAlreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'This vaccine already has an appointment for this child.'**
  String get appointmentsVaccineAlreadyBooked;

  /// No description provided for @appointmentsDigitalPass.
  ///
  /// In en, this message translates to:
  /// **'Digital pass'**
  String get appointmentsDigitalPass;

  /// No description provided for @apptDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment date'**
  String get apptDateLabel;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @ageUnderOneMonth.
  ///
  /// In en, this message translates to:
  /// **'Under one month'**
  String get ageUnderOneMonth;

  /// No description provided for @commonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get commonCompleted;

  /// No description provided for @certGraduationTitle.
  ///
  /// In en, this message translates to:
  /// **'Vaccination certificate'**
  String get certGraduationTitle;

  /// No description provided for @certAwaitingCompletion.
  ///
  /// In en, this message translates to:
  /// **'Waiting for vaccinations to complete'**
  String get certAwaitingCompletion;

  /// No description provided for @certNoQrYet.
  ///
  /// In en, this message translates to:
  /// **'No QR code yet'**
  String get certNoQrYet;

  /// No description provided for @certQrHint.
  ///
  /// In en, this message translates to:
  /// **'The code will appear after vaccinations are complete'**
  String get certQrHint;

  /// No description provided for @certDoseDate.
  ///
  /// In en, this message translates to:
  /// **'Dose date: {date}'**
  String certDoseDate(String date);

  /// No description provided for @accountTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose account type'**
  String get accountTypeTitle;

  /// No description provided for @accountTypeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the type that fits you before creating an account'**
  String get accountTypeSubtitle;

  /// No description provided for @accountTypeFooterNote.
  ///
  /// In en, this message translates to:
  /// **'You can later extend the app to more account types.'**
  String get accountTypeFooterNote;

  /// No description provided for @accountTypeParentTitle.
  ///
  /// In en, this message translates to:
  /// **'Mother & child'**
  String get accountTypeParentTitle;

  /// No description provided for @accountTypeParentDesc.
  ///
  /// In en, this message translates to:
  /// **'Track the national vaccination record, monitor growth stages, and get alerts for upcoming doses for your children.'**
  String get accountTypeParentDesc;

  /// No description provided for @accountTypeSchoolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Schools'**
  String get accountTypeSchoolsTitle;

  /// No description provided for @accountTypeSchoolsDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage school health certificates, document student check-ups, and verify grade 1 & 10 vaccination completion.'**
  String get accountTypeSchoolsDesc;

  /// No description provided for @accountTypeUniTitle.
  ///
  /// In en, this message translates to:
  /// **'Universities'**
  String get accountTypeUniTitle;

  /// No description provided for @accountTypeUniDesc.
  ///
  /// In en, this message translates to:
  /// **'Obtain communicable-disease clearance for registration and follow student health files at university clinics.'**
  String get accountTypeUniDesc;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @optionComingSoonSnackbar.
  ///
  /// In en, this message translates to:
  /// **'This option will be available soon'**
  String get optionComingSoonSnackbar;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get couldNotOpenLink;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get faqTitle;

  /// No description provided for @helpSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & contact'**
  String get helpSupportTitle;

  /// No description provided for @helpSupportIntro.
  ///
  /// In en, this message translates to:
  /// **'We are happy to help via hotline or social channels.'**
  String get helpSupportIntro;

  /// No description provided for @labelHotline.
  ///
  /// In en, this message translates to:
  /// **'Hotline'**
  String get labelHotline;

  /// No description provided for @labelWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get labelWhatsapp;

  /// No description provided for @labelInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get labelInstagram;

  /// No description provided for @labelFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get labelFacebook;

  /// No description provided for @healthCentersTitle.
  ///
  /// In en, this message translates to:
  /// **'Health centers'**
  String get healthCentersTitle;

  /// No description provided for @healthLocationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. You can still pan the map manually.'**
  String get healthLocationServicesOff;

  /// No description provided for @healthLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not granted. The map shows Amman; enable location in app settings to see your position.'**
  String get healthLocationDenied;

  /// No description provided for @healthGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Child vaccination guide at health centers'**
  String get healthGuideTitle;

  /// No description provided for @healthGuideIntro.
  ///
  /// In en, this message translates to:
  /// **'This information is for the Maternal & Child Health section in health centers, which handles vaccinations.'**
  String get healthGuideIntro;

  /// No description provided for @helpPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpPageTitle;

  /// No description provided for @helpWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Manaa'**
  String get helpWelcomeTitle;

  /// No description provided for @helpWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Here you will find quick answers about using the app. You can update this text later without changing the page structure.'**
  String get helpWelcomeBody;

  /// No description provided for @helpLoginCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in & create account'**
  String get helpLoginCardTitle;

  /// No description provided for @helpLoginCardBody.
  ///
  /// In en, this message translates to:
  /// **'Use your national ID and password on the sign-in screen. If you do not have an account, choose “Create account” and follow the steps.'**
  String get helpLoginCardBody;

  /// No description provided for @helpChildrenCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Children & appointments'**
  String get helpChildrenCardTitle;

  /// No description provided for @helpChildrenCardBody.
  ///
  /// In en, this message translates to:
  /// **'After signing in you can follow your children, book vaccination appointments, and view certificates from the bottom tabs.'**
  String get helpChildrenCardBody;

  /// No description provided for @helpMapCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Health centers'**
  String get helpMapCardTitle;

  /// No description provided for @helpMapCardBody.
  ///
  /// In en, this message translates to:
  /// **'From the Health centers tab in the start bar you can view an Amman map and useful vaccination information.'**
  String get helpMapCardBody;

  /// No description provided for @helpSupportCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Need support?'**
  String get helpSupportCardTitle;

  /// No description provided for @helpSupportCardBody.
  ///
  /// In en, this message translates to:
  /// **'For technical or medical data issues, contact the responsible authority or the relevant health center.'**
  String get helpSupportCardBody;

  /// No description provided for @tipsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tipsPageTitle;

  /// No description provided for @tipsHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents’ guide to child vaccination in Jordan'**
  String get tipsHeroTitle;

  /// No description provided for @tipsHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'General reliable information; always consult clinical staff if unsure.'**
  String get tipsHeroSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
