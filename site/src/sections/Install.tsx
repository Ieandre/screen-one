import { type CSSProperties, useEffect, useRef, useState } from 'react'
import { ButtonLink } from '../components/Button'
import { APK_URL, DOWNLOADER_CODE, MACOS_URL, WINDOWS_URL } from '../config'
import { useI18n } from '../i18n/context'
import { useReducedMotion, useSeenOnce } from '../lib/hooks'
import styles from './Install.module.css'

/** A digit, the eraser or the key that sends the code. */
type Key = string

/** The keypad of a remote: three to a line, the eraser and Go around the 0. */
const keys: readonly Key[] = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'erase', '0', 'go']

/** Downloader codes are a few digits long. */
const longestCode = 8

/** The pace of the remote: the selection moves, then the key is pressed. */
const pace = { start: 450, move: 230, press: 120, release: 130 }

const wait = (ms: number) => new Promise((resolve) => window.setTimeout(resolve, ms))

/**
 * How to install the app. On the TV, the Downloader code types itself on a
 * keypad, key after key, as the remote will; on a computer, the APK is one
 * button away, and so are the versions for Windows and macOS.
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
    if (!boardSeen || played || DOWNLOADER_CODE === null) return
    const code = DOWNLOADER_CODE
    let cancelled = false

    const tap = async (key: Key) => {
      setSelected(key)
      await wait(pace.move)
      if (cancelled) return false
      setPressed(true)
      await wait(pace.press)
      if (cancelled) return false
      setPressed(false)
      return true
    }

    const play = async () => {
      setTyped('')
      if (!reduced) {
        await wait(pace.start)
        for (const digit of code) {
          if (cancelled || !(await tap(digit))) return
          setTyped((text) => text + digit)
          await wait(pace.release)
        }
        if (cancelled || !(await tap('go'))) return
        await wait(pace.release)
      }
      if (cancelled) return
      setTyped(code)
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
    if (key === 'go') return
    setTyped((text) => {
      if (key === 'erase') return text.slice(0, -1)
      if (text.length >= longestCode) return text
      return text + key
    })
  }

  const keyClass = (key: Key) =>
    [
      styles.key,
      key === 'erase' || key === 'go' ? styles.word : '',
      selected === key ? styles.selected : '',
      selected === key && pressed ? styles.pressed : '',
    ].join(' ')

  const label = (key: Key) =>
    key === 'erase' ? t.install.erase : key === 'go' ? t.install.go : key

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
          <div className={styles.computers}>
            <p className={styles.computersLabel}>{t.install.computers}</p>
            <div className={styles.computerLinks}>
              <ButtonLink href={WINDOWS_URL} variant="glass" size="small" icon="download">
                {t.install.windows}
              </ButtonLink>
              <ButtonLink href={MACOS_URL} variant="glass" size="small" icon="download">
                {t.install.macos}
              </ButtonLink>
            </div>
            <p className={styles.computersRequirements}>
              {t.install.windowsRequirements} · {t.install.macosRequirements}
            </p>
            <p className={styles.computersRequirements}>{t.install.macosFirstOpening}</p>
          </div>
        </div>
      </div>

      <div ref={boardRef} className={styles.tv}>
        <div className={styles.keypad} aria-hidden="true">
          {keys.map((key, order) => (
            <button
              key={key}
              type="button"
              tabIndex={-1}
              className={keyClass(key)}
              style={{ '--order': order } as CSSProperties}
              onClick={() => press(key)}
            >
              {label(key)}
            </button>
          ))}
        </div>

        <div className={styles.side}>
          <p className={styles.codeLabel}>{t.install.codeLabel}</p>
          <div className={styles.field} aria-hidden="true">
            {DOWNLOADER_CODE === null ? (
              <span className={styles.missing}>—</span>
            ) : (
              <span className={styles.typed}>{typed}</span>
            )}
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
