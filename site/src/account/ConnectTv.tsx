import { useEffect, useState } from 'react'
import { Button } from '../components/Button'
import { useI18n } from '../i18n/context'
import styles from './Account.module.css'
import { connectTv, type Session } from './account'
import { codeOf } from './box'
import type { TvLink } from './link'
import { Page } from './Page'
import { useAsk } from './useAsk'

/** Signs the TV scanned in, once its code is seen to be the same. */
export function ConnectTv({
  session,
  tv,
  onOther,
  onAccount,
  onSignedOut,
}: {
  readonly session: Session
  readonly tv: TvLink
  readonly onOther: () => void
  readonly onAccount: () => void
  readonly onSignedOut: () => void
}) {
  const { t } = useI18n()
  const texts = t.account.tv
  const [code, setCode] = useState('')
  const [done, setDone] = useState(false)
  const { ask, busy, failure, message } = useAsk()

  useEffect(() => {
    void codeOf(tv.id).then(setCode)
  }, [tv])
  useEffect(() => {
    if (failure === 'signedOut') onSignedOut()
  }, [failure, onSignedOut])

  const connect = () =>
    void ask(async () => {
      await connectTv(session, tv)
      setDone(true)
    })

  return (
    <Page
      title={done ? texts.done : texts.title}
      lead={done ? texts.doneLead : texts.as(session.email)}
    >
      <figure className={`${styles.tv} ${done ? styles.lit : ''}`}>
        <div className={styles.screen}>
          {/* Read digit by digit, as they are compared. */}
          <span className={styles.code} aria-label={[...code].join(' ')}>
            {code}
          </span>
        </div>
        <span className={styles.stand} />
        {!done && <figcaption>{texts.check}</figcaption>}
      </figure>
      <p className={styles.message} role="alert">
        {message}
      </p>
      <div className={styles.actions}>
        {done ? (
          <Button variant="glass" onClick={onAccount}>
            {texts.toAccount}
          </Button>
        ) : (
          <>
            <Button busy={busy} onClick={connect}>
              {busy ? t.account.wait : texts.connect}
            </Button>
            <button type="button" className={styles.quiet} disabled={busy} onClick={onOther}>
              {texts.other}
            </button>
          </>
        )}
      </div>
    </Page>
  )
}
