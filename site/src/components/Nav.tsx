import { useLenis } from 'lenis/react'
import { useState } from 'react'
import logo from '../../../design/logo/02-logo/horizontal-fond-sombre.svg'
import { useI18n } from '../i18n/context'
import { ButtonLink } from './Button'
import { LanguageSwitch } from './LanguageSwitch'
import styles from './Nav.module.css'

/** How far down the page the bar may hide. */
const hideAfter = 320

/**
 * The bar at the top. It steps aside while the page goes down and comes
 * back as soon as it goes up, as the menu of the app.
 */
export function Nav() {
  const { t } = useI18n()
  const [hidden, setHidden] = useState(false)
  const [shaded, setShaded] = useState(false)

  useLenis((lenis) => {
    const y = lenis.animatedScroll
    setShaded(y > 24)
    if (y <= hideAfter || lenis.direction === -1) setHidden(false)
    else if (lenis.direction === 1) setHidden(true)
  })

  return (
    <header
      className={[styles.nav, hidden ? styles.hidden : '', shaded ? styles.shaded : '']
        .join(' ')
        .trim()}
    >
      <a className={styles.home} href="#top" aria-label={t.nav.home}>
        <img src={logo} alt="" width={163} height={30} />
      </a>
      <div className={styles.end}>
        <LanguageSwitch />
        <ButtonLink href="#download" variant="glass" size="small">
          {t.nav.download}
        </ButtonLink>
      </div>
    </header>
  )
}
