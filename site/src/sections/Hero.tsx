import { useRef, useState } from 'react'
import moving from '../../../docs/readme/screenshots/home-motion.webp'
import still from '../../../docs/readme/source/banner-shot.webp'
import { ButtonLink } from '../components/Button'
import { DOWNLOADER_CODE, REPOSITORY_URL } from '../config'
import { useI18n } from '../i18n/context'
import { useReducedMotion } from '../lib/hooks'
import { useLightsOn } from '../lib/lights'
import { easeBrand, easeGlide, lerp, segment } from '../lib/motion'
import { pinProgress, useScrollFrame } from '../lib/scroll'
import styles from './Hero.module.css'

/** The corner of the screen while it stands between the two words. */
const screenRadius = 22

interface Metrics {
  width: number
  height: number
  coverWidth: number
  coverHeight: number
  slotWidth: number
  slotHeight: number
  portrait: boolean
}

/**
 * The opening. A line of light crosses the dark room and opens into a
 * screen, set between the two words of the name. As the page scrolls, the
 * screen grows until it fills the room, pushing the words apart, and the
 * promise comes up over it.
 */
export function Hero() {
  const { t } = useI18n()
  const reduced = useReducedMotion()
  const [opened, setOpened] = useState(false)
  const [movingLoaded, setMovingLoaded] = useState(false)

  const sectionRef = useRef<HTMLElement>(null)
  const stageRef = useRef<HTMLDivElement>(null)
  const slotRef = useRef<HTMLDivElement>(null)
  const screenRef = useRef<HTMLDivElement>(null)
  const movingRef = useRef<HTMLDivElement>(null)
  const firstRef = useRef<HTMLSpanElement>(null)
  const secondRef = useRef<HTMLSpanElement>(null)
  const roomRef = useRef<HTMLDivElement>(null)
  const captionRef = useRef<HTMLDivElement>(null)
  const veilRef = useRef<HTMLDivElement>(null)
  const overlayRef = useRef<HTMLDivElement>(null)
  const linesRef = useRef<(HTMLElement | null)[]>([])
  const metrics = useRef<Metrics | null>(null)

  useLightsOn(still)

  const measure = (): Metrics | null => {
    const stage = stageRef.current
    const slot = slotRef.current
    const screen = screenRef.current
    if (!stage || !slot || !screen) return null
    const width = stage.clientWidth
    const height = stage.clientHeight
    // The screen is laid out at the size where it covers the room, and
    // drawn smaller: shrunk, a picture stays sharp; grown, it would blur.
    const coverWidth = Math.max(width, (height * 16) / 9)
    const coverHeight = (coverWidth * 9) / 16
    screen.style.width = `${coverWidth}px`
    screen.style.height = `${coverHeight}px`
    return {
      width,
      height,
      coverWidth,
      coverHeight,
      slotWidth: slot.offsetWidth,
      slotHeight: slot.offsetHeight,
      portrait: height > width,
    }
  }

  useScrollFrame(() => {
    const section = sectionRef.current
    const stage = stageRef.current
    const screen = screenRef.current
    const first = firstRef.current
    const second = secondRef.current
    if (!section || !stage || !screen || !first || !second) return

    let m = metrics.current
    if (!m || m.width !== stage.clientWidth || m.height !== stage.clientHeight) {
      m = measure()
      metrics.current = m
    }
    if (!m) return

    const p = reduced ? 0 : pinProgress(section)

    // The screen grows until it covers the room.
    const grow = easeGlide(segment(p, 0, 0.5))
    const scale = lerp(m.slotWidth / m.coverWidth, 1, grow)
    const radius = lerp(screenRadius, 0, segment(grow, 0.8, 1))
    screen.style.transform = `translate(-50%, -50%) scale(${scale})`
    screen.style.setProperty('--radius', `${radius / scale}px`)

    // The words keep to the edges of the screen, and fade as they leave.
    const spread = m.portrait
      ? (m.coverHeight * scale - m.slotHeight) / 2
      : (m.coverWidth * scale - m.slotWidth) / 2
    const axis = m.portrait ? (d: number) => `0, ${d}px` : (d: number) => `${d}px, 0`
    first.style.transform = `translate3d(${axis(-spread)}, 0)`
    second.style.transform = `translate3d(${axis(spread)}, 0)`
    const wordsOpacity = String(1 - segment(p, 0.1, 0.32))
    first.style.opacity = wordsOpacity
    second.style.opacity = wordsOpacity

    if (roomRef.current) roomRef.current.style.opacity = String(1 - segment(p, 0, 0.16))
    if (captionRef.current) {
      captionRef.current.style.opacity = String(1 - segment(p, 0, 0.08))
    }

    // The moving home screen gives way to a still, sharp one as it grows.
    if (movingRef.current) {
      const shown = 1 - segment(p, 0.28, 0.46)
      movingRef.current.style.opacity = String(shown)
      movingRef.current.style.visibility = shown > 0 ? '' : 'hidden'
    }

    if (veilRef.current) veilRef.current.style.opacity = String(segment(p, 0.42, 0.62))

    const overlay = overlayRef.current
    if (overlay) {
      linesRef.current.forEach((line, i) => {
        if (!line) return
        const shown = easeBrand(segment(p, 0.55 + i * 0.06, 0.75 + i * 0.06))
        line.style.transform = `translate3d(0, ${(1 - shown) * 48}px, 0)`
        line.style.opacity = String(shown)
      })
      overlay.inert = p < 0.62
    }
  })

  const line = (i: number) => (element: HTMLElement | null) => {
    linesRef.current[i] = element
  }

  return (
    <section
      id="top"
      ref={sectionRef}
      className={`${styles.hero} ${reduced ? styles.reduced : ''}`}
      aria-labelledby="hero-title"
    >
      <div ref={stageRef} className={styles.stage}>
        <div ref={roomRef} className={styles.room} aria-hidden="true">
          <div className={styles.roomLight}>
            <img className={styles.ambience} src={still} alt="" />
            <img className={styles.reflection} src={still} alt="" />
          </div>
        </div>

        <h1 id="hero-title" className={styles.name}>
          <span ref={firstRef} className={`${styles.word} ${styles.first}`}>
            <span className={styles.wordInner}>Screen</span>
          </span>
          <span ref={slotRef} className={styles.slot} aria-hidden="true" />
          <span ref={secondRef} className={`${styles.word} ${styles.second}`}>
            <span className={styles.wordInner}>One</span>
          </span>
          <span className="visually-hidden">{` — ${t.hero.tagline}`}</span>
        </h1>

        <div className={styles.line} aria-hidden="true" />

        <div
          ref={screenRef}
          className={`${styles.screen} ${opened ? styles.opened : ''}`}
          onAnimationEnd={(event) => {
            if (event.target === event.currentTarget) setOpened(true)
          }}
        >
          <div className={styles.media}>
            <img
              className={styles.still}
              src={still}
              alt={t.hero.screenAlt}
              width={1920}
              height={1080}
            />
            <div ref={movingRef} className={styles.movingLayer}>
              <img
                className={`${styles.moving} ${movingLoaded ? styles.loaded : ''}`}
                src={opened ? moving : undefined}
                alt=""
                width={960}
                height={540}
                onLoad={() => setMovingLoaded(true)}
              />
            </div>
          </div>
        </div>

        <div ref={veilRef} className={styles.veil} aria-hidden="true" />

        <div ref={captionRef} className={styles.caption} aria-hidden="true">
          <p className={styles.tagline}>{t.hero.tagline}</p>
          <span className={styles.cue}>{t.hero.scroll}</span>
        </div>

        {!reduced && (
          <div ref={overlayRef} className={styles.overlay}>
            <HeroCopy line={line} />
          </div>
        )}
      </div>

      {reduced && (
        <div className={styles.staticCopy}>
          <HeroCopy />
        </div>
      )}
    </section>
  )
}

/** The promise and the two buttons; [line] collects what the scroll reveals. */
function HeroCopy({
  line = () => undefined,
}: {
  line?: (i: number) => ((element: HTMLElement | null) => void) | undefined
}) {
  const { t } = useI18n()
  const count = t.hero.headline.length
  return (
    <>
      <h2 className={styles.headline}>
        {t.hero.headline.map((text, i) => (
          <span key={text} ref={line(i)} className={styles.headlineLine}>
            {text}
          </span>
        ))}
      </h2>
      <p ref={line(count)} className={styles.body}>
        {t.hero.body}
      </p>
      <div ref={line(count + 1)} className={styles.actions}>
        <ButtonLink href="#download" icon="download">
          {t.hero.download}
        </ButtonLink>
        <ButtonLink href={REPOSITORY_URL} variant="glass" icon="code" external>
          {t.hero.source}
        </ButtonLink>
        {DOWNLOADER_CODE !== null && (
          <p className={styles.tvCode}>
            {t.hero.tvCode} <span className={styles.tvCodeDigits}>{DOWNLOADER_CODE}</span>
          </p>
        )}
      </div>
    </>
  )
}
