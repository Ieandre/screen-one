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
 *
 * On the home page, it appears once the opening has played; on another
 * page, at once, and its links lead back to the home page. Over the living
 * room ([still]), it never leaves.
 */
export function Nav({
  home = false,
  still = false,
}: {
  readonly home?: boolean
  readonly still?: boolean
}) {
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
        <img src={logo} alt="" width={163} height={30} />
      </a>
      <div className={styles.end}>
        <LanguageSwitch />
        <ButtonLink href={home ? '#download' : '../#download'} variant="glass" size="small">
          {t.nav.download}
        </ButtonLink>
      </div>
    </header>
  )
}
