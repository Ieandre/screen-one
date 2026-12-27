import type { AccountTexts } from '../account/texts'

export type Language = 'fr' | 'en'

/** A screen of the app, in the gallery. */
export interface ScreenCopy {
  readonly title: string
  readonly text: string
  /** What the screenshot shows, for those who cannot see it. */
  readonly alt: string
}

/** A step to install the app. */
export interface Step {
  readonly title: string
  /** The Downloader code goes on after its title. */
  readonly code?: true
  readonly text: string
}

/** How to install the app on a computer. */
export interface ComputerInstall {
  readonly name: string
  readonly download: string
  readonly requirements: string
  readonly steps: readonly Step[]
}

/** The title and description of a page, for browsers and search engines. */
export interface Meta {
  readonly title: string
  readonly description: string
}

/** A part of a section of the privacy policy: a paragraph, or a list. */
export type PolicyBlock = string | { readonly list: readonly string[] }

/** A section of the privacy policy. */
export interface PolicySection {
  readonly title: string
  readonly blocks: readonly PolicyBlock[]
  /** Where to read more, under the text. */
  readonly links?: readonly { readonly label: string; readonly href: string }[]
}

/** The privacy policy, the page `privacy/`. */
export interface Policy {
  readonly meta: Meta
  readonly title: string
  /** When it last changed. */
  readonly updated: string
  /** What it says, in one sentence. */
  readonly lead: string
  /** The sentence after it. */
  readonly leadMore: string
  readonly sections: readonly PolicySection[]
}

/** Every text of the site, in one language. */
export interface Dictionary {
  readonly language: Language
  readonly meta: Meta
  readonly skipToDownload: string
  readonly languageSwitch: { readonly label: string; readonly other: Language }
  readonly nav: {
    /** The logo, on the home page: back to its top. */
    readonly home: string
    /** The logo, on another page: to the home page. */
    readonly homePage: string
    readonly download: string
    /** To the page of the account, signed out, then signed in. */
    readonly account: string
    readonly myAccount: string
  }
  readonly hero: {
    readonly tagline: string
    readonly scroll: string
    readonly headline: readonly [string, string]
    readonly body: string
    readonly download: string
    readonly source: string
    /** Before the Downloader code, under the buttons. */
    readonly tvCode: string
    readonly screenAlt: string
  }
  readonly screens: {
    readonly title: readonly string[]
    readonly hintKeys: string
    readonly hint: string
    readonly previous: string
    readonly next: string
    readonly items: readonly ScreenCopy[]
    /** In the living room: where the screens are, on two lines. */
    readonly places: { readonly tv: readonly string[]; readonly pc: readonly string[] }
    /** The film left on the TV goes on on the computer, thanks to the account. */
    readonly follows: {
      readonly place: readonly string[]
      readonly title: string
      readonly text: string
    }
  }
  readonly install: {
    /** Goes on with the name of the device: « TV », « PC » or « Mac ». */
    readonly title: string
    readonly tv: {
      readonly name: string
      /** Over the Downloader code. */
      readonly typeCode: string
      readonly steps: readonly Step[]
      readonly requirements: string
      readonly preferFile: string
      readonly download: string
    }
    readonly pc: ComputerInstall & {
      /** What Windows shows the first time, in its own words. */
      readonly warning: {
        readonly title: string
        readonly more: string
        readonly allow: string
        readonly refuse: string
      }
    }
    readonly mac: ComputerInstall & {
      /** What the settings of macOS show after the first try, in its words. */
      readonly warning: {
        readonly title: string
        readonly text: string
        readonly allow: string
      }
    }
  }
  readonly footer: {
    readonly legal: string
    readonly tmdb: string
    readonly source: string
    readonly license: string
    readonly privacy: string
  }
  readonly privacy: Policy
  readonly account: AccountTexts
}
