import { useMemo, useRef } from 'react'
import { useI18n } from '../i18n/context'
import { useReducedMotion } from '../lib/hooks'
import { lerp, segment } from '../lib/motion'
import { pinProgress, useScrollFrame } from '../lib/scroll'
import styles from './Manifesto.module.css'

/** The opacity of a word not reached yet. */
const unlit = 0.14

/**
 * What Screen One is, and is not, in one sentence. The page holds still
 * while the scroll lights it, word after word, up to its last word.
 */
export function Manifesto() {
  const { t } = useI18n()
  const reduced = useReducedMotion()
  const sectionRef = useRef<HTMLElement>(null)
  const wordsRef = useRef<(HTMLSpanElement | null)[]>([])

  const words = useMemo(
    () => [
      ...t.manifesto.text.split(' ').map((text) => ({ text, accent: false })),
      { text: t.manifesto.accent, accent: true },
    ],
    [t],
  )

  useScrollFrame(() => {
    const section = sectionRef.current
    if (!section) return
    const p = reduced ? 1 : pinProgress(section)
    const count = words.length
    words.forEach((_, i) => {
      const word = wordsRef.current[i]
      if (!word) return
      const start = 0.1 + (i / count) * 0.6
      word.style.opacity = String(lerp(unlit, 1, segment(p, start, start + 0.14)))
    })
  })

  return (
    <section
      ref={sectionRef}
      className={`${styles.manifesto} ${reduced ? styles.reduced : ''}`}
    >
      <div className={styles.stage}>
        <p className={styles.text}>
          {words.map(({ text, accent }, i) => (
            <span
              key={`${i}-${text}`}
              ref={(element) => {
                wordsRef.current[i] = element
              }}
              className={accent ? `${styles.word} ${styles.accent}` : styles.word}
            >
              {text}
              {i < words.length - 1 ? ' ' : ''}
            </span>
          ))}
        </p>
      </div>
    </section>
  )
}
