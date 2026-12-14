export type Language = 'fr' | 'en'

/** The texts of the app's screen « Ajoutez votre abonnement » (app_*.arb). */
export interface PairingTv {
  readonly title: string
  readonly lead: string
  readonly qrLabel: string
  readonly waiting: string
  readonly connected: string
  readonly received: string
  readonly open: string
  readonly typeCode: string
  readonly receivedTitle: string
  readonly privacy: string
}

/** The texts of the page the TV serves to the phone (app_*.arb). */
export interface PairingPhone {
  readonly title: string
  readonly forTv: string
  readonly credentials: string
  readonly link: string
  readonly server: string
  readonly username: string
  readonly password: string
  readonly send: string
  readonly localOnly: string
  readonly sent: string
  readonly next: string
}

/** A screen of the app, in the gallery. */
export interface ScreenCopy {
  readonly title: string
  readonly text: string
  /** What the screenshot shows, for those who cannot see it. */
  readonly alt: string
}

/** A step to install the app, laid out as the tips of « Bonne séance ». */
export interface Tip {
  readonly keys: string
  readonly title: string
  readonly text: string
}

/** Every text of the site, in one language. */
export interface Dictionary {
  readonly language: Language
  readonly meta: { readonly title: string; readonly description: string }
  readonly skipToDownload: string
  readonly languageSwitch: { readonly label: string; readonly other: Language }
  readonly nav: { readonly home: string; readonly download: string }
  readonly hero: {
    readonly tagline: string
    readonly scroll: string
    readonly headline: readonly string[]
    readonly body: string
    readonly download: string
    readonly source: string
    /** Before the Downloader code, under the buttons. */
    readonly tvCode: string
    readonly screenAlt: string
  }
  readonly manifesto: { readonly text: string; readonly accent: string }
  readonly pairing: {
    readonly title: readonly string[]
    readonly body: string
    readonly tv: PairingTv
    readonly phone: PairingPhone
  }
  readonly screens: {
    readonly title: readonly string[]
    readonly hintKeys: string
    readonly hint: string
    readonly previous: string
    readonly next: string
    readonly items: readonly ScreenCopy[]
  }
  readonly install: {
    readonly title: readonly string[]
    readonly download: string
    readonly requirements: string
    readonly windows: string
    readonly codeLabel: string
    readonly erase: string
    readonly go: string
    readonly tips: readonly Tip[]
  }
  readonly footer: {
    readonly legal: string
    readonly tmdb: string
    readonly source: string
    readonly license: string
  }
}
