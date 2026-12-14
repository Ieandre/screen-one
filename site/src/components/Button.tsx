import type { ReactNode } from 'react'
import styles from './Button.module.css'

interface ButtonLinkProps {
  href: string
  children: ReactNode
  /** Champagne, as the main button of the app; or glass, as its others. */
  variant?: 'champagne' | 'glass'
  size?: 'large' | 'small'
  icon?: 'download' | 'code'
  external?: boolean
}

/** A link drawn as a button of the app: it steps forward when selected. */
export function ButtonLink({
  href,
  children,
  variant = 'champagne',
  size = 'large',
  icon,
  external = false,
}: ButtonLinkProps) {
  return (
    <a
      className={`${styles.button} ${styles[variant]} ${styles[size]}`}
      href={href}
      {...(external ? { target: '_blank', rel: 'noreferrer' } : {})}
    >
      {icon && <Icon name={icon} />}
      <span>{children}</span>
    </a>
  )
}

function Icon({ name }: { name: 'download' | 'code' }) {
  return (
    <svg
      className={styles.icon}
      viewBox="0 0 24 24"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      {name === 'download' ? (
        <>
          <path d="M12 3.5v11" />
          <path d="m7 10 5 5 5-5" />
          <path d="M4.5 19.5h15" />
        </>
      ) : (
        <>
          <path d="m8.5 7-5 5 5 5" />
          <path d="m15.5 7 5 5-5 5" />
        </>
      )}
    </svg>
  )
}
