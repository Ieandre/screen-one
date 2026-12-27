/** Why the account refused, or did not answer: each has its text. */
export type FailureKind =
  | 'unreachable'
  | 'wrongCredentials'
  | 'emailTaken'
  | 'invalidEmail'
  | 'tooManyRequests'
  | 'signedOut'
  /** The link of the email was used, or is too old. */
  | 'linkExpired'
  /** The code of the TV was used already. */
  | 'codeUsed'
  | 'unreadable'

export class AccountFailure extends Error {
  readonly kind: FailureKind

  constructor(kind: FailureKind, detail = '') {
    super(detail === '' ? kind : `${kind}: ${detail}`)
    this.name = 'AccountFailure'
    this.kind = kind
  }
}
