import { useLenis } from 'lenis/react'
import { useState, useSyncExternalStore } from 'react'
import symbol from '../../../design/logo/01-symbole/s1-petites-tailles-fond-sombre.svg'
import logo from '../../../design/logo/02-logo/horizontal-fond-sombre.svg'
import { keptSession } from '../account/sessionKept'
import { HAS_ACCOUNTS } from '../config'
import { useI18n } from '../i18n/context'
import { ButtonLink } from './Button'
import { LanguageSwitch } from './LanguageSwitch'
import styles from './Nav.module.css'

/** « Back » may show the page as it was before signing in or out. */
const onReturn = (changed: () => void) => {
  window.addEventListener('pageshow', changed)
  return () => window.removeEventListener('pageshow', changed)
}

/** How far down the page the bar may hide. */
const hideAfter = 320

/**
 * The bar at the top. It steps aside while the page goes down and comes
 * back as soon as it goes up, as the menu of the app.
 *
 * On the home page, it appears once the opening has played; on another
 * page, at once, and its links lead back to the home page. Over the living
 * room ([still]), it never leaves. The page of the account ([account]) does
 * not lead to itself.
 */
export function Nav({
  home = false,
  still = false,
  account = false,
}: {
  readonly home?: boolean
  readonly still?: boolean
  readonly account?: boolean
}) {
  const { t } = useI18n()
  const [hidden, setHidden] = useState(false)
  const [shaded, setShaded] = useState(false)
  const signedIn = useSyncExternalStore(onReturn, () => keptSession() !== null)
  const accountLabel = signedIn ? t.nav.myAccount : t.nav.account

  useLenis((lenis) => {
    const y = lenis.animatedScroll
    setShaded(y > 24)
    if (y <= hideAfter || lenis.direction === -1) setHidden(false)
    else if (lenis.direction === 1) setHidden(true)
  })

  return (
    <header
      className={[
        styles.nav,
        home && !still ? '' : styles.shown,
        hidden ? styles.hidden : '',
        shaded || still ? styles.shaded : '',
      ]
        .join(' ')
        .trim()}
    >
      <a
        className={styles.home}
        href={home ? '#top' : '../'}
        aria-label={home ? t.nav.home : t.nav.homePage}
      >
        <picture>
          <source media="(max-width: 480px)" srcSet={symbol} />
          <img src={logo} alt="" width={163} height={30} />
        </picture>
      </a>
      <div className={styles.end}>
        <LanguageSwitch />
        {HAS_ACCOUNTS && !account && (
          <a
            className={styles.account}
            href={home ? 'account/' : '../account/'}
            aria-label={accountLabel}
          >
            <span>{accountLabel}</span>
            {/* On a phone, there is no room for the words. */}
            <svg
              viewBox="0 0 24 24"
              aria-hidden="true"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
            >
              <circle cx="12" cy="8" r="4" />
              <path d="M4.5 20c1-3.6 4-5.5 7.5-5.5s6.5 1.9 7.5 5.5" />
            </svg>
          </a>
        )}
        <ButtonLink href={home ? '#download' : '../#download'} variant="glass" size="small">
          {t.nav.download}
        </ButtonLink>
      </div>
    </header>
  )
}
