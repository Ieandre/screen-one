import { type ReactNode, useEffect, useRef } from 'react'
import styles from './Account.module.css'

/**
 * A step of the account: what it is on the left, what to do on the right;
 * one under the other on a phone.
 */
export function Page({
  title,
  lead,
  said = null,
  children,
}: {
  readonly title: string
  readonly lead?: ReactNode
  /** What has just been done. */
  readonly said?: string | null
  readonly children: ReactNode
}) {
  const heading = useRef<HTMLHeadingElement>(null)

  // Each step starts at its top; the one before took the focus away with it.
  useEffect(() => {
    window.scrollTo(0, 0)
    heading.current?.focus({ preventScroll: true })
  }, [title])

  return (
    <div className={styles.page}>
      <header className={styles.head}>
        <h1 ref={heading} tabIndex={-1} className={styles.title}>
          {title}
        </h1>
        {lead && <p className={styles.lead}>{lead}</p>}
      </header>
      <div className={styles.body}>
        <p className={styles.said} role="status">
          {said}
        </p>
        {children}
      </div>
    </div>
  )
}
