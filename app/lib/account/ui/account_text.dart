import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// The texts of the account that depend on what happened.
extension AccountText on AppLocalizations {
  /// What to say of [failure], and what to do about it.
  String accountFailureOf(AccountFailure failure) => switch (failure) {
    AccountUnreachable() || AccountChangedMeanwhile() => accountUnreachable,
    AccountWrongCredentials() => accountWrong,
    AccountEmailTaken() => accountEmailTaken,
    AccountInvalidEmail() => accountEmailInvalid,
    AccountTooManyRequests() => accountTooMany,
    AccountSignedOut() => accountAgainTitle,
    AccountUnreadable() => accountFailed,
  };
}
