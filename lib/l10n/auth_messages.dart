import '../auth/auth_error_code.dart';
import '../auth/auth_service.dart';
import 'app_localizations.dart';

/// يترجم [AuthException] حسب لغة الواجهة.
String translateAuthException(AppLocalizations l, AuthException e) {
  switch (e.code) {
    case AuthErrorCode.invalidNationalIdOrPassword:
      return l.authInvalidNationalIdOrPassword;
    case AuthErrorCode.invalidNationalIdEmail:
      return l.authInvalidNationalIdEmail;
    case AuthErrorCode.userDisabled:
      return l.authUserDisabled;
    case AuthErrorCode.networkFailed:
      return l.authNetworkFailed;
    case AuthErrorCode.tooManyRequests:
      return l.authTooManyRequests;
    case AuthErrorCode.nationalIdEmailInUse:
      return l.authNationalIdEmailInUse;
    case AuthErrorCode.weakPassword:
      return l.authWeakPassword;
    case AuthErrorCode.signInUnknown:
      return l.authSignInUnknown(e.detail ?? '');
    case AuthErrorCode.nationalIdRequired:
      return l.authNationalIdRequired;
    case AuthErrorCode.passwordTooShort:
      return l.authPasswordTooShort;
    case AuthErrorCode.nationalIdAlreadyRegistered:
      return l.authNationalIdAlreadyRegistered;
    case AuthErrorCode.signUpFailed:
      return l.authSignUpFailed;
    case AuthErrorCode.signInCompleteFailed:
      return l.authSignInCompleteFailed;
    case AuthErrorCode.noUserProfileInDatabase:
      return l.authNoUserProfileInDatabase;
    case AuthErrorCode.noSignedInUser:
      return l.authNoSignedInUser;
    case AuthErrorCode.phoneRequired:
      return l.authPhoneRequired;
    case AuthErrorCode.phoneTooShort:
      return l.authPhoneTooShort;
    case AuthErrorCode.userDocumentNotFound:
      return l.authUserDocumentNotFound;
    case AuthErrorCode.savePhoneFailed:
      return l.authSavePhoneFailed(e.detail ?? '');
    case AuthErrorCode.newPasswordTooShort:
      return l.authNewPasswordTooShort;
    case AuthErrorCode.wrongCurrentPassword:
      return l.authWrongCurrentPassword;
    case AuthErrorCode.requiresRecentLogin:
      return l.authRequiresRecentLogin;
    case AuthErrorCode.changePasswordUnknown:
      return l.authChangePasswordUnknown(e.detail ?? '');
  }
}
