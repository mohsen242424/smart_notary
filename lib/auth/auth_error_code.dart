/// رموز أخطاء المصادقة — تُترجم في الواجهة عبر [AppLocalizations].
enum AuthErrorCode {
  invalidNationalIdOrPassword,
  invalidNationalIdEmail,
  userDisabled,
  networkFailed,
  tooManyRequests,
  nationalIdEmailInUse,
  weakPassword,
  signInUnknown,

  nationalIdRequired,
  passwordTooShort,
  nationalIdAlreadyRegistered,
  signUpFailed,
  signInCompleteFailed,
  noUserProfileInDatabase,

  noSignedInUser,
  phoneRequired,
  phoneTooShort,
  userDocumentNotFound,
  savePhoneFailed,

  newPasswordTooShort,
  wrongCurrentPassword,
  requiresRecentLogin,
  changePasswordUnknown,
}
