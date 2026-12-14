import { type ReactNode, useLayoutEffect, useMemo, useState } from 'react'
import { dictionaries, LanguageContext } from './context'
import type { Language } from './types'

const storageKey = 'screen-one-language'

const isLanguage = (value: unknown): value is Language =>
  value === 'fr' || value === 'en'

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

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [language, setLanguageState] = useState<Language>(
    () => storedLanguage() ?? browserLanguage(),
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
    const { meta } = dictionaries[language]
    document.documentElement.lang = language
    document.title = meta.title
    document
      .querySelector('meta[name="description"]')
      ?.setAttribute('content', meta.description)
  }, [language])

  return <LanguageContext value={value}>{children}</LanguageContext>
}
