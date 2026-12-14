import { type CSSProperties, useEffect, useRef, useState } from 'react'
import { ButtonLink } from '../components/Button'
import { APK_URL, SHORT_ADDRESS } from '../config'
import { useI18n } from '../i18n/context'
import { useReducedMotion, useSeenOnce } from '../lib/hooks'
import styles from './Install.module.css'

type Key = string

/**
 * The keys of the on-screen keyboard of the app, six to a line, then the
 * signs of an address, the space and the eraser, two places wide.
 */
const keys: readonly { key: Key; wide: boolean }[] = [
  ...[...'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-'].map((key) => ({ key, wide: false })),
  { key: 'space', wide: true },
  { key: 'erase', wide: true },
]

const keyOf = (char: string): Key => (char === ' ' ? 'space' : char.toUpperCase())

/** The pace of the remote: the selection moves, then the key is pressed. */
const pace = { start: 450, move: 190, press: 110, release: 110 }

const wait = (ms: number) => new Promise((resolve) => window.setTimeout(resolve, ms))

/**
 * How to install the app. The on-screen keyboard of the app types the short
 * address by itself, key after key, as the remote will on the TV.
 */
export function Install() {
  const { t } = useI18n()
  const reduced = useReducedMotion()
  const sectionRef = useRef<HTMLElement>(null)
  const boardRef = useRef<HTMLDivElement>(null)
  const sectionSeen = useSeenOnce(sectionRef, 0.15)
  const boardSeen = useSeenOnce(boardRef, 0.55)

  const [typed, setTyped] = useState('')
  const [selected, setSelected] = useState<Key | null>(null)
  const [pressed, setPressed] = useState(false)
  const [played, setPlayed] = useState(false)

  useEffect(() => {
    if (!boardSeen || played) return
    let cancelled = false

    const play = async () => {
      setTyped('')
      if (!reduced) {
        await wait(pace.start)
        for (const char of SHORT_ADDRESS) {
          if (cancelled) return
          setSelected(keyOf(char))
          await wait(pace.move)
          if (cancelled) return
          setPressed(true)
          await wait(pace.press)
          if (cancelled) return
          setPressed(false)
          setTyped((text) => text + char)
          await wait(pace.release)
        }
      }
      if (cancelled) return
      setTyped(SHORT_ADDRESS)
      setSelected(null)
      setPlayed(true)
    }

    void play()
    return () => {
      cancelled = true
    }
  }, [boardSeen, played, reduced])

  const press = (key: Key) => {
    if (!played) return
    setSelected(key)
    setTyped((text) => {
      if (key === 'erase') return text.slice(0, -1)
      if (text.length >= 28) return text
      return text + (key === 'space' ? ' ' : key.toLowerCase())
    })
  }

  const keyClass = (key: Key, wide = false) =>
    [
      styles.key,
      wide ? styles.wide : '',
      selected === key ? styles.selected : '',
      selected === key && pressed ? styles.pressed : '',
    ].join(' ')

  const label = (key: Key) =>
    key === 'space' ? t.install.space : key === 'erase' ? t.install.erase : key

  return (
    <section
      id="download"
      ref={sectionRef}
      className={`${styles.install} ${sectionSeen ? styles.seen : ''}`}
      aria-labelledby="install-title"
    >
      <div className={styles.top}>
        <h2 id="install-title" className={styles.title}>
          {t.install.title.map((line) => (
            <span key={line} className={styles.titleLine}>
              <span className={styles.titleInner}>{line}</span>
            </span>
          ))}
        </h2>
        <div className={styles.cta}>
          <ButtonLink href={APK_URL} icon="download">
            {t.install.download}
          </ButtonLink>
          <p className={styles.requirements}>{t.install.requirements}</p>
          <p className={styles.windows}>{t.install.windows}</p>
        </div>
      </div>

      <div ref={boardRef} className={styles.tv}>
        <div className={styles.keyboard} aria-hidden="true">
          {keys.map(({ key, wide }, order) => (
            <button
              key={key}
              type="button"
              tabIndex={-1}
              className={keyClass(key, wide)}
              style={{ '--order': order } as CSSProperties}
              onClick={() => press(key)}
            >
              {label(key)}
            </button>
          ))}
        </div>

        <div className={styles.side}>
          <div className={styles.field} aria-hidden="true">
            <span className={styles.typed}>{typed}</span>
            <span className={styles.caret} />
          </div>
          <ol className={styles.tips}>
            {t.install.tips.map((tip) => (
              <li key={tip.title} className={styles.tip}>
                <span className={styles.tipKeys}>{tip.keys}</span>
                <span className={styles.tipTitle}>{tip.title}</span>
                <span className={styles.tipText}>{tip.text}</span>
              </li>
            ))}
          </ol>
        </div>
      </div>
    </section>
  )
}
