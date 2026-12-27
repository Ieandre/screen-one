import { useCallback, useEffect, useState } from 'react'
import { Button } from '../components/Button'
import { useI18n } from '../i18n/context'
import styles from './Account.module.css'
import { choosePassword, emailOfLink, type Session } from './account'
import { AccountForm, PasswordField } from './Fields'
import { Page } from './Page'
import { useAsk } from './useAsk'

/** Chooses a password with the link of the email a forgotten one sends. */
export function NewPassword({
  code,
  onSignedIn,
  onAgain,
}: {
  readonly code: string
  readonly onSignedIn: (session: Session) => void
  readonly onAgain: () => void
}) {
  const { t } = useI18n()
  const texts = t.account.reset
  const [email, setEmail] = useState<string | null>(null)
  const { ask, busy, failure, message } = useAsk()

  const look = useCallback(
    () => void ask(async () => setEmail(await emailOfLink(code))),
    [ask, code],
  )
  useEffect(look, [look])

  if (failure === 'linkExpired') {
    return (
      <Page title={texts.title} lead={texts.expired}>
        <Button onClick={onAgain}>{texts.again}</Button>
      </Page>
    )
  }
  if (email === null) {
    return (
      <Page title={texts.title} lead={message ?? t.account.wait}>
        {failure && <Button onClick={look}>{t.account.retry}</Button>}
      </Page>
    )
  }
  return (
    <Page title={texts.title} lead={texts.lead(email)}>
      <AccountForm
        action={texts.save}
        busy={busy}
        message={message}
        onSend={(typed) =>
          void ask(async () => onSignedIn(await choosePassword(code, email, typed('password'))))
        }
      >
        {/* For the password manager, that keeps both. */}
        <input type="hidden" name="username" autoComplete="username" value={email} />
        <PasswordField label={texts.password} chosen />
        <p className={styles.note}>{texts.after}</p>
      </AccountForm>
    </Page>
  )
}
