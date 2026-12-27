import { useRef } from 'react'
import logo from '../../../design/logo/02-logo/horizontal-fond-sombre.svg'
import tmdbLogo from '../assets/tmdb.svg'
import { LICENSE_URL, REPOSITORY_URL } from '../config'
import { useI18n } from '../i18n/context'
import { useSeenOnce } from '../lib/hooks'
import styles from './Footer.module.css'
import { LanguageSwitch } from './LanguageSwitch'

/**
 * What Screen One is not, the credit to TMDB, and the name, as large as the
 * page, under [page].
 */
export function Footer({ page }: { readonly page: 'home' | 'privacy' | 'account' }) {
  const { t } = useI18n()
  const ref = useRef<HTMLElement>(null)
  const seen = useSeenOnce(ref, 0.2)

  return (
    <footer ref={ref} className={`${styles.footer} ${seen ? styles.seen : ''}`}>
      <div className={styles.row}>
        <div className={styles.legal}>
          <p>{t.footer.legal}</p>
          {/* TMDB asks for its logo next to the notice (themoviedb.org/about/logos-attribution). */}
          <p className={styles.tmdb}>
            <a href="https://www.themoviedb.org" target="_blank" rel="noreferrer">
              <img className={styles.tmdbLogo} src={tmdbLogo} alt="TMDB" width={92} height={12} />
            </a>
            <span>{t.footer.tmdb}</span>
          </p>
        </div>
        <div className={styles.links}>
          <a href={REPOSITORY_URL} target="_blank" rel="noreferrer">
            {t.footer.source}
          </a>
          <a href={LICENSE_URL} target="_blank" rel="noreferrer">
            {t.footer.license}
          </a>
          <a
            href={{ home: 'privacy/', privacy: './', account: '../privacy/' }[page]}
            aria-current={page === 'privacy' ? 'page' : undefined}
          >
            {t.footer.privacy}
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
