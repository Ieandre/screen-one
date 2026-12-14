import { createContext, use } from 'react'
import { en } from './en'
import { fr } from './fr'
import type { Dictionary, Language } from './types'

export const dictionaries: Record<Language, Dictionary> = { fr, en }

export interface LanguageContextValue {
  /** Every text of the site, in the language chosen. */
  readonly t: Dictionary
  readonly setLanguage: (language: Language) => void
}

export const LanguageContext = createContext<LanguageContextValue | null>(null)

/** The texts of the site in the visitor's language. */
export function useI18n(): LanguageContextValue {
  const value = use(LanguageContext)
  if (!value) throw new Error('useI18n is used outside of LanguageProvider')
  return value
}
