import { type ReactNode, useLayoutEffect, useMemo, useState } from 'react'
import { dictionaries, LanguageContext } from './context'
import type { Dictionary, Language, Meta } from './types'

const storageKey = 'screen-one-language'

const isLanguage = (value: unknown): value is Language =>
  value === 'fr' || value === 'en'

/**
 * The language a link asks for (`?lang=fr`), as the app's QR code does: it
 * wins for this visit, without being kept.
 */
function linkLanguage(): Language | null {
  const value = new URLSearchParams(window.location.search).get('lang')
  return isLanguage(value) ? value : null
}

/** The language the visitor chose last time, if the browser lets us keep it. */
function storedLanguage(): Language | null {
  try {
    const value = localStorage.getItem(storageKey)
    return isLanguage(value) ? value : null
  } catch (error) {
    // Storage can be blocked (private browsing, strict settings): the
    // browser's languages decide instead.
    console.debug('The language chosen cannot be read back', error)
    return null
  }
}

function storeLanguage(language: Language) {
  try {
    localStorage.setItem(storageKey, language)
  } catch (error) {
    console.debug('The language chosen cannot be kept', error)
  }
}

/** French for French speakers, English for everyone else. */
function browserLanguage(): Language {
  for (const tag of navigator.languages) {
    const code = tag.slice(0, 2).toLowerCase()
    if (isLanguage(code)) return code
  }
  return 'en'
}

const homeMeta = (t: Dictionary): Meta => t.meta

export function LanguageProvider({
  children,
  meta = homeMeta,
}: {
  readonly children: ReactNode
  /** The title and description of the page, in the language chosen. */
  readonly meta?: (t: Dictionary) => Meta
}) {
  const [language, setLanguageState] = useState<Language>(
    () => linkLanguage() ?? storedLanguage() ?? browserLanguage(),
  )

  const value = useMemo(
    () => ({
      t: dictionaries[language],
      setLanguage: (next: Language) => {
        storeLanguage(next)
        setLanguageState(next)
      },
    }),
    [language],
  )

  useLayoutEffect(() => {
    const { title, description } = meta(dictionaries[language])
    document.documentElement.lang = language
    document.title = title
    document
      .querySelector('meta[name="description"]')
      ?.setAttribute('content', description)
  }, [language, meta])

  return <LanguageContext value={value}>{children}</LanguageContext>
}
