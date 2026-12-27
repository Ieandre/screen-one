import { useLenis } from 'lenis/react'
import { useEffect, useEffectEvent, useRef, useState } from 'react'
import films from '../../../docs/readme/screenshots/films.webp'
import grid from '../../../docs/readme/screenshots/grid.webp'
import player from '../../../docs/readme/screenshots/player.webp'
import search from '../../../docs/readme/screenshots/search.webp'
import series from '../../../docs/readme/screenshots/series.webp'
import title from '../../../docs/readme/screenshots/title.webp'
import { useI18n } from '../i18n/context'
import { useReducedMotion } from '../lib/hooks'
import { clamp, easeGlide, segment } from '../lib/motion'
import { pinProgress, pinScrollTop, useScrollFrame } from '../lib/scroll'
import styles from './Screens.module.css'

/** The screenshots, in the order of `screens.items` in the dictionaries. */
const pictures = [films, title, series, grid, search, player] as const

interface Metrics {
  width: number
  itemWidth: number
  firstLeft: number
  step: number
}

/**
 * The screens of the app, one after the other, as the remote moves the
 * selection on the TV: the screen in front steps forward and a glint
 * crosses it, the others wait in the dark. The arrow keys move it too.
 */
export function Screens() {
  const { t } = useI18n()
  const reduced = useReducedMotion()
  const lenis = useLenis()
  const [active, setActive] = useState(0)
  const activeRef = useRef(0)

  const sectionRef = useRef<HTMLElement>(null)
  const stageRef = useRef<HTMLDivElement>(null)
  const trackRef = useRef<HTMLDivElement>(null)
  const itemsRef = useRef<(HTMLButtonElement | null)[]>([])
  const dimsRef = useRef<(HTMLSpanElement | null)[]>([])
  const metrics = useRef<Metrics | null>(null)

  const count = pictures.length
  const items = t.screens.items

  useScrollFrame(() => {
    const section = sectionRef.current
    const stage = stageRef.current
    const track = trackRef.current
    const first = itemsRef.current[0]
    const second = itemsRef.current[1]
    if (reduced || !section || !stage || !track || !first || !second) return

    if (metrics.current?.width !== stage.clientWidth) {
      metrics.current = {
        width: stage.clientWidth,
        itemWidth: first.offsetWidth,
        firstLeft: first.offsetLeft,
        step: second.offsetLeft - first.offsetLeft,
      }
    }
    const m = metrics.current

    // The selection rests on each screen, then glides to the next.
    const scrolled = pinProgress(section) * (count - 1)
    const base = Math.floor(scrolled)
    const position = Math.min(
      count - 1,
      base + easeGlide(segment(scrolled - base, 0.22, 0.78)),
    )

    const x = m.width / 2 - (m.firstLeft + position * m.step + m.itemWidth / 2)
    track.style.transform = `translate3d(${x}px, 0, 0)`

    itemsRef.current.forEach((item, i) => {
      if (!item) return
      const away = Math.min(1, Math.abs(i - position))
      item.style.transform = `translate3d(0, ${-(1 - away) * 14}px, 0) scale(${1 - 0.1 * away})`
      const dim = dimsRef.current[i]
      if (dim) dim.style.opacity = String(away * 0.62)
    })

    const nearest = Math.round(position)
    if (nearest !== activeRef.current) {
      activeRef.current = nearest
      setActive(nearest)
    }
  })

  const goTo = (index: number) => {
    const section = sectionRef.current
    if (!section) return
    const target = clamp(index, 0, count - 1)
    if (reduced) {
      itemsRef.current[target]?.scrollIntoView({ inline: 'center', block: 'nearest' })
      activeRef.current = target
      setActive(target)
      return
    }
    const top = pinScrollTop(section, target / (count - 1))
    if (lenis) lenis.scrollTo(top, { duration: 1.1, easing: easeGlide })
    else window.scrollTo({ top, behavior: 'smooth' })
  }

  // The arrow keys move the selection while the gallery holds the screen.
  const onKey = useEffectEvent((event: KeyboardEvent) => {
    if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return
    if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey) return
    const section = sectionRef.current
    if (!section || reduced) return
    const rect = section.getBoundingClientRect()
    if (rect.top > 1 || rect.bottom < window.innerHeight - 1) return
    event.preventDefault()
    goTo(activeRef.current + (event.key === 'ArrowRight' ? 1 : -1))
  })

  useEffect(() => {
    const listener = (event: KeyboardEvent) => onKey(event)
    window.addEventListener('keydown', listener)
    return () => window.removeEventListener('keydown', listener)
  }, [])

  const current = items[active]

  return (
    <section
      ref={sectionRef}
      className={`${styles.screens} ${reduced ? styles.reduced : ''}`}
      aria-labelledby="screens-title"
    >
      <div ref={stageRef} className={styles.stage}>
        <header className={styles.header}>
          <h2 id="screens-title" className={styles.title}>
            {t.screens.title.map((line) => (
              <span key={line} className={styles.titleLine}>
                {line}
              </span>
            ))}
          </h2>
          <div className={styles.hint}>
            <div className={styles.arrows}>
              <button
                type="button"
                className={styles.round}
                aria-label={t.screens.previous}
                disabled={active === 0}
                onClick={() => goTo(activeRef.current - 1)}
              >
                <Chevron direction="left" />
              </button>
              <button
                type="button"
                className={styles.round}
                aria-label={t.screens.next}
                disabled={active === count - 1}
                onClick={() => goTo(activeRef.current + 1)}
              >
                <Chevron direction="right" />
              </button>
            </div>
            <p className={styles.hintText}>
              <span className={styles.keys} aria-hidden="true">
                {t.screens.hintKeys}
              </span>
              {t.screens.hint}
            </p>
          </div>
        </header>

        <div className={styles.viewport}>
          <div ref={trackRef} className={styles.track}>
            {pictures.map((picture, i) => (
              <button
                key={picture}
                type="button"
                ref={(element) => {
                  itemsRef.current[i] = element
                }}
                className={`${styles.item} ${i === active ? styles.active : ''}`}
                aria-current={i === active}
                aria-label={items[i]?.title}
                onClick={() => goTo(i)}
              >
                <span className={styles.frame}>
                  <img
                    src={picture}
                    alt={items[i]?.alt ?? ''}
                    width={1920}
                    height={1080}
                    loading="lazy"
                    decoding="async"
                  />
                  <span className={styles.glint} aria-hidden="true" />
                  <span
                    ref={(element) => {
                      dimsRef.current[i] = element
                    }}
                    className={styles.dim}
                    aria-hidden="true"
                  />
                </span>
              </button>
            ))}
          </div>
        </div>

        <div className={styles.caption} aria-live="polite">
          {current && (
            <div key={active} className={styles.captionInner}>
              <p className={styles.captionTitle}>{current.title}</p>
              <p className={styles.captionText}>{current.text}</p>
              {active === count - 1 && (
                <p className={styles.captionText}>{t.screens.follows.text}</p>
              )}
            </div>
          )}
        </div>
      </div>
    </section>
  )
}

function Chevron({ direction }: { direction: 'left' | 'right' }) {
  return (
    <svg
      viewBox="0 0 24 24"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d={direction === 'left' ? 'm14.5 6-6 6 6 6' : 'm9.5 6 6 6-6 6'} />
    </svg>
  )
}
