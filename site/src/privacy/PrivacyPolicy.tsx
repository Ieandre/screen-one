import { useRef } from 'react'
import { useI18n } from '../i18n/context'
import type { PolicySection } from '../i18n/types'
import { useSeenOnce } from '../lib/hooks'
import styles from './PrivacyPolicy.module.css'

/**
 * The policy: its title and what it says in one sentence, then each section,
 * its title held on the left while its text goes by.
 */
export function PrivacyPolicy() {
  const { t } = useI18n()
  const policy = t.privacy

  return (
    <article className={styles.policy}>
      <header className={styles.head}>
        <h1 className={styles.title}>
          <span className={styles.titleInner}>{policy.title}</span>
        </h1>
        <p className={styles.updated}>{policy.updated}</p>
        <p className={styles.lead}>
          {policy.lead} <span className={styles.leadMore}>{policy.leadMore}</span>
        </p>
      </header>
      {policy.sections.map((section) => (
        <Section key={section.title} section={section} />
      ))}
    </article>
  )
}

function Section({ section }: { readonly section: PolicySection }) {
  const ref = useRef<HTMLElement>(null)
  const seen = useSeenOnce(ref, 0.15)

  return (
    <section ref={ref} className={`${styles.section} ${seen ? styles.seen : ''}`}>
      <h2 className={styles.sectionTitle}>{section.title}</h2>
      <div className={styles.body}>
        {section.blocks.map((block) =>
          typeof block === 'string' ? (
            <p key={block}>{block}</p>
          ) : (
            <ul key={block.list[0]} className={styles.list}>
              {block.list.map((item) => (
                <li key={item}>{item}</li>
              ))}
            </ul>
          ),
        )}
        {section.links && (
          <p className={styles.links}>
            {section.links.map((link) => (
              <a key={link.href} href={link.href} target="_blank" rel="noreferrer">
                {link.label}
                <span className={styles.arrow} aria-hidden="true">
                  ↗
                </span>
              </a>
            ))}
          </p>
        )}
      </div>
    </section>
  )
}
