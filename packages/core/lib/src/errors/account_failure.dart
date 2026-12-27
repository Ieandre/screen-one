import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_failure.freezed.dart';

/// An expected failure of the Screen One account.
///
/// None of them carries an email, a password or a key.
@freezed
sealed class AccountFailure with _$AccountFailure implements Exception {
  /// The service did not answer: the app goes on with what the device keeps.
  const factory unreachable() = AccountUnreachable;

  /// The email or the password is wrong: the service does not say which.
  const factory wrongCredentials() = AccountWrongCredentials;

  /// An account already has this email.
  const factory emailTaken() = AccountEmailTaken;

  /// This is not an email.
  const factory invalidEmail() = AccountInvalidEmail;

  /// Too many tries, or the free quota of the day is spent.
  const factory tooManyRequests() = AccountTooManyRequests;

  /// The device is no longer signed in: the password changed elsewhere, or
  /// the account was deleted.
  const factory signedOut() = AccountSignedOut;

  /// Another device changed the account meanwhile: read it again first.
  const factory changedMeanwhile() = AccountChangedMeanwhile;

  /// The service answered something that could not be read. [detail] tells
  /// what, for the logs.
  const factory unreadable(String detail) = AccountUnreadable;
}
