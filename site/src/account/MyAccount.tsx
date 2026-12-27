import { type ReactNode, useCallback, useEffect, useState } from 'react'
import { Button, ButtonLink } from '../components/Button'
import { useI18n } from '../i18n/context'
import styles from './Account.module.css'
import {
  type AccountProfile,
  changePassword,
  deleteAccount,
  profilesOf,
  type Session,
} from './account'
import { AccountForm, PasswordField } from './Fields'
import { Page } from './Page'
import { useAsk } from './useAsk'

/** « Mon compte »: its profiles, its password, and the way out. */
export function MyAccount({
  session,
  onChanged,
  onSignOut,
  onRemoved,
}: {
  readonly session: Session
  readonly onChanged: (session: Session) => void
  readonly onSignOut: () => void
  readonly onRemoved: () => void
}) {
  const { t } = useI18n()
  const texts = t.account.mine
  const [said, setSaid] = useState<string | null>(null)

  return (
    <Page title={texts.title} lead={session.email} said={said}>
      <Section title={texts.profiles}>
        <Profiles session={session} onSignedOut={onSignOut} />
      </Section>
      <Section title={texts.password}>
        <Folded
          label={texts.change}
          form={(close) => (
            <ChangePassword
              session={session}
              onCancel={close}
              onDone={(changed) => {
                onChanged(changed)
                setSaid(texts.changed)
                close()
              }}
            />
          )}
        />
      </Section>
      <div className={styles.section}>
        <Button variant="glass" onClick={onSignOut}>
          {texts.signOut}
        </Button>
      </div>
      <Section title={texts.removeTitle} text={texts.removeLead}>
        <Folded
          label={texts.remove}
          form={(close) => (
            <Remove session={session} onCancel={close} onDone={onRemoved} />
          )}
        />
      </Section>
    </Page>
  )
}

function Section({
  title,
  text,
  children,
}: {
  readonly title: string
  readonly text?: string
  readonly children: ReactNode
}) {
  return (
    <section className={styles.section}>
      <h2 className={styles.sectionTitle}>{title}</h2>
      {text && <p className={styles.note}>{text}</p>}
      {children}
    </section>
  )
}

/** A button that gives way to the form it opens. */
function Folded({
  label,
  form,
}: {
  readonly label: string
  readonly form: (close: () => void) => ReactNode
}) {
  const [open, setOpen] = useState(false)
  if (open) return form(() => setOpen(false))
  return (
    <button type="button" className={styles.quiet} onClick={() => setOpen(true)}>
      {label}
    </button>
  )
}

function Profiles({
  session,
  onSignedOut,
}: {
  readonly session: Session
  readonly onSignedOut: () => void
}) {
  const { t } = useI18n()
  const texts = t.account.mine
  const [profiles, setProfiles] = useState<readonly AccountProfile[] | null>(null)
  const { ask, failure, message } = useAsk()

  const load = useCallback(
    () => void ask(async () => setProfiles(await profilesOf(session))),
    [ask, session],
  )
  useEffect(load, [load])
  useEffect(() => {
    if (failure === 'signedOut') onSignedOut()
  }, [failure, onSignedOut])

  if (message) {
    return (
      <>
        <p className={styles.message}>{message}</p>
        <button type="button" className={styles.quiet} onClick={load}>
          {t.account.retry}
        </button>
      </>
    )
  }
  if (!profiles) return <div className={styles.avatars} aria-busy="true" />
  if (profiles.length === 0) {
    return (
      <>
        <p className={styles.note}>{texts.empty}</p>
        <div>
          <ButtonLink href="../#download" icon="download">
            {texts.install}
          </ButtonLink>
        </div>
      </>
    )
  }
  return (
    <ul className={styles.avatars}>
      {profiles.map((profile) => (
        <li key={profile.id}>
          <span className={styles.avatar} data-color={profile.color % 8} aria-hidden="true">
            {[...profile.name][0]}
          </span>
          <span className={styles.name}>{profile.name}</span>
          {profile.kid > 0 && (
            <span className={styles.kid}>{texts.kid(profile.kid === 1 ? 10 : 12)}</span>
          )}
        </li>
      ))}
    </ul>
  )
}

function ChangePassword({
  session,
  onCancel,
  onDone,
}: {
  readonly session: Session
  readonly onCancel: () => void
  readonly onDone: (session: Session) => void
}) {
  const { t } = useI18n()
  const texts = t.account.mine
  const { ask, busy, message } = useAsk({ wrongCredentials: t.account.wrongPassword })
  return (
    <AccountForm
      action={t.account.reset.save}
      busy={busy}
      message={message}
      after={<Cancel disabled={busy} onClick={onCancel} />}
      onSend={(typed) =>
        void ask(async () => onDone(await changePassword(session, typed('current'), typed('next'))))
      }
    >
      <p className={styles.note}>{texts.changeLead}</p>
      <PasswordField name="current" label={texts.current} />
      <PasswordField name="next" label={texts.next} chosen />
    </AccountForm>
  )
}

function Remove({
  session,
  onCancel,
  onDone,
}: {
  readonly session: Session
  readonly onCancel: () => void
  readonly onDone: () => void
}) {
  const { t } = useI18n()
  const texts = t.account.mine
  const { ask, busy, message } = useAsk({ wrongCredentials: t.account.wrongPassword })
  return (
    <AccountForm
      action={texts.remove}
      danger
      busy={busy}
      message={message}
      after={<Cancel disabled={busy} onClick={onCancel} />}
      onSend={(typed) =>
        void ask(async () => {
          await deleteAccount(session, typed('current'))
          onDone()
        })
      }
    >
      <PasswordField name="current" label={texts.current} />
    </AccountForm>
  )
}

function Cancel({ disabled, onClick }: { readonly disabled: boolean; readonly onClick: () => void }) {
  const { t } = useI18n()
  return (
    <button type="button" className={styles.quiet} disabled={disabled} onClick={onClick}>
      {t.account.mine.cancel}
    </button>
  )
}
