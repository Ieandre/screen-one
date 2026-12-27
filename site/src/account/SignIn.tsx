import { useRef, useState } from 'react'
import { useI18n } from '../i18n/context'
import styles from './Account.module.css'
import { create, sendPasswordLink, type Session, signIn } from './account'
import { AccountForm, EmailField, PasswordField } from './Fields'
import { Page } from './Page'
import { useAsk } from './useAsk'

/** Signs in, or creates an account: for this browser, or for the TV scanned. */
export function SignIn({
  creating,
  forTv,
  said,
  onSignedIn,
}: {
  readonly creating: boolean
  readonly forTv: boolean
  /** What has just been done: « Compte supprimé ». */
  readonly said: string | null
  readonly onSignedIn: (session: Session) => void
}) {
  const { t } = useI18n()
  const texts = t.account.signIn
  const [isNew, setIsNew] = useState(creating)
  const [linkSentTo, setLinkSentTo] = useState<string | null>(null)
  const { ask, busy, message } = useAsk()
  const form = useRef<HTMLDivElement>(null)

  const sendLink = () => {
    const field = form.current?.querySelector<HTMLInputElement>('input[type="email"]')
    const email = field?.value.trim() ?? ''
    void ask(async () => {
      await sendPasswordLink(email, t.language)
      setLinkSentTo(email)
    })
  }

  return (
    <Page
      title={forTv ? texts.tvTitle : texts.title}
      lead={forTv ? texts.tvLead : texts.lead}
      said={linkSentTo === null ? said : texts.linkSent(linkSentTo)}
    >
      <div ref={form} className={styles.panel}>
        <div className={styles.tabs}>
          {[false, true].map((value) => (
            <button
              key={String(value)}
              type="button"
              className={styles.tab}
              aria-pressed={isNew === value}
              onClick={() => setIsNew(value)}
            >
              {value ? texts.createTab : texts.signInTab}
            </button>
          ))}
        </div>
        <AccountForm
          action={isNew ? texts.create : texts.signInTab}
          busy={busy}
          message={message}
          after={
            isNew ? null : (
              <button type="button" className={styles.quiet} disabled={busy} onClick={sendLink}>
                {texts.forgotten}
              </button>
            )
          }
          onSend={(typed) =>
            void ask(async () => {
              const enter = isNew ? create : signIn
              onSignedIn(await enter(typed('email'), typed('password')))
            })
          }
        >
          <EmailField />
          <PasswordField key={String(isNew)} label={texts.password} chosen={isNew} />
        </AccountForm>
        <p className={styles.note}>
          {texts.privacy}{' '}
          <a href="../privacy/" className={styles.link}>
            {texts.policy}
          </a>
        </p>
      </div>
    </Page>
  )
}
