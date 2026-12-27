import { type ReactNode, type SubmitEvent, useId, useState } from 'react'
import { Button } from '../components/Button'
import { useI18n } from '../i18n/context'
import { passwordMinLength } from './account'
import styles from './Account.module.css'

/** What was typed, by the name of the field. */
export type Typed = (name: string) => string

/**
 * A form of the account: its fields, why it failed, then its button. What
 * is missing is said before anything is sent.
 */
export function AccountForm({
  children,
  action,
  busy,
  message,
  after,
  danger = false,
  onSend,
}: {
  readonly children: ReactNode
  readonly action: string
  readonly busy: boolean
  readonly message: string | null
  /** Beside the button. */
  readonly after?: ReactNode
  readonly danger?: boolean
  readonly onSend: (typed: Typed) => void
}) {
  const { t } = useI18n()
  const [missing, setMissing] = useState<string | null>(null)

  const send = (event: SubmitEvent<HTMLFormElement>) => {
    event.preventDefault()
    const form = event.currentTarget
    const data = new FormData(form)
    const typed: Typed = (name) => String(data.get(name) ?? '')
    for (const field of form.querySelectorAll('input')) {
      const said = lack(field, typed(field.name))
      if (said) {
        setMissing(said)
        field.focus()
        return
      }
    }
    setMissing(null)
    onSend(typed)
  }

  const lack = (field: HTMLInputElement, value: string): string | null => {
    if (field.type === 'email' && value.trim() === '') return t.account.missing.email
    if (field.type === 'email') return null
    if (value === '') return t.account.missing.password
    return field.autocomplete === 'new-password' && value.length < passwordMinLength
      ? t.account.tooShort
      : null
  }

  return (
    <form className={styles.form} onSubmit={send} noValidate>
      {children}
      <p className={styles.message} role="alert">
        {busy ? null : (missing ?? message)}
      </p>
      <div className={styles.actions}>
        <Button type="submit" variant={danger ? 'danger' : 'champagne'} busy={busy}>
          {busy ? t.account.wait : action}
        </Button>
        {after}
      </div>
    </form>
  )
}

export function EmailField({ value }: { readonly value?: string | undefined }) {
  const { t } = useI18n()
  const id = useId()
  return (
    <div className={styles.field}>
      <label htmlFor={id}>{t.account.signIn.email}</label>
      <div className={styles.box}>
        <input
          id={id}
          name="email"
          type="email"
          inputMode="email"
          autoComplete="username"
          autoCapitalize="none"
          spellCheck={false}
          defaultValue={value}
        />
      </div>
    </div>
  )
}

export function PasswordField({
  label,
  name = 'password',
  chosen = false,
}: {
  readonly label: string
  readonly name?: string
  /** A password being chosen, not the one in use. */
  readonly chosen?: boolean
}) {
  const { t } = useI18n()
  const id = useId()
  const [shown, setShown] = useState(false)
  const texts = t.account.signIn
  return (
    <div className={styles.field}>
      <label htmlFor={id}>{label}</label>
      <div className={styles.box}>
        <input
          id={id}
          name={name}
          type={shown ? 'text' : 'password'}
          autoComplete={chosen ? 'new-password' : 'current-password'}
          autoCapitalize="none"
          spellCheck={false}
          placeholder={chosen ? texts.passwordHint : undefined}
        />
        <button
          type="button"
          className={styles.show}
          aria-controls={id}
          onClick={() => setShown((value) => !value)}
        >
          {shown ? texts.hide : texts.show}
        </button>
      </div>
    </div>
  )
}
