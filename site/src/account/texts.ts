import type { Meta } from '../i18n/types'
import type { FailureKind } from './failure'

/** Every text of the pages of the account, in one language. */
export interface AccountTexts {
  readonly meta: Meta
  readonly signIn: {
    readonly title: string
    readonly lead: string
    /** Opened by the QR code of a TV. */
    readonly tvTitle: string
    readonly tvLead: string
    readonly signInTab: string
    readonly createTab: string
    readonly email: string
    readonly password: string
    readonly passwordHint: string
    readonly show: string
    readonly hide: string
    readonly create: string
    readonly forgotten: string
    readonly linkSent: (email: string) => string
    readonly privacy: string
    readonly policy: string
  }
  readonly reset: {
    readonly title: string
    readonly lead: (email: string) => string
    /** What a forgotten password costs. */
    readonly after: string
    readonly password: string
    readonly save: string
    readonly expired: string
    readonly again: string
  }
  readonly tv: {
    readonly title: string
    readonly check: string
    readonly as: (email: string) => string
    readonly connect: string
    readonly other: string
    readonly done: string
    readonly doneLead: string
    readonly toAccount: string
  }
  readonly mine: {
    readonly title: string
    readonly profiles: string
    readonly kid: (age: number) => string
    /** No device is signed in yet. */
    readonly empty: string
    readonly install: string
    readonly password: string
    readonly change: string
    readonly changeLead: string
    readonly current: string
    readonly next: string
    readonly changed: string
    readonly signOut: string
    readonly remove: string
    readonly removeTitle: string
    readonly removeLead: string
    readonly removed: string
    readonly cancel: string
  }
  readonly wait: string
  readonly retry: string
  readonly missing: { readonly email: string; readonly password: string }
  readonly tooShort: string
  readonly wrongPassword: string
  readonly failures: Readonly<Record<FailureKind, string>>
}
