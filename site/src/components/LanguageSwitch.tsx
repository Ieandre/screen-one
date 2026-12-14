import { useI18n } from '../i18n/context'
import type { Language } from '../i18n/types'
import styles from './LanguageSwitch.module.css'

const languages: readonly Language[] = ['fr', 'en']

/** FR · EN, as the « Langue · Language » setting of the app. */
export function LanguageSwitch() {
  const { t, setLanguage } = useI18n()
  return (
    <div className={styles.switch} role="group" aria-label="Langue · Language">
      {languages.map((code) => (
        <button
          key={code}
          type="button"
          lang={code}
          className={styles.option}
          aria-pressed={t.language === code}
          aria-label={code === t.language ? undefined : t.languageSwitch.label}
          onClick={() => setLanguage(code)}
        >
          {code.toUpperCase()}
        </button>
      ))}
    </div>
  )
}
