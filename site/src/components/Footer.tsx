import { useRef } from 'react'
import logo from '../../../design/logo/02-logo/horizontal-fond-sombre.svg'
import { LICENSE_URL, REPOSITORY_URL } from '../config'
import { useI18n } from '../i18n/context'
import { useSeenOnce } from '../lib/hooks'
import styles from './Footer.module.css'
import { LanguageSwitch } from './LanguageSwitch'

/** What Screen One is not, the credit to TMDB, and the name, as large as the page. */
export function Footer() {
  const { t } = useI18n()
  const ref = useRef<HTMLElement>(null)
  const seen = useSeenOnce(ref, 0.2)

  return (
    <footer ref={ref} className={`${styles.footer} ${seen ? styles.seen : ''}`}>
      <div className={styles.row}>
        <div className={styles.legal}>
          <p>{t.footer.legal}</p>
          <p className={styles.tmdb}>{t.footer.tmdb}</p>
        </div>
        <div className={styles.links}>
          <a href={REPOSITORY_URL} target="_blank" rel="noreferrer">
            {t.footer.source}
          </a>
          <a href={LICENSE_URL} target="_blank" rel="noreferrer">
            {t.footer.license}
          </a>
          <LanguageSwitch />
        </div>
      </div>
      <div className={styles.mark}>
        <img src={logo} alt="Screen One" width={943} height={174} />
      </div>
    </footer>
  )
}
