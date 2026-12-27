import { ReactLenis } from 'lenis/react'
import { useCallback, useEffect, useState } from 'react'
import { Footer } from '../components/Footer'
import { Nav } from '../components/Nav'
import { useI18n } from '../i18n/context'
import { LanguageProvider } from '../i18n/LanguageProvider'
import type { Dictionary } from '../i18n/types'
import { scrollOptions } from '../setup'
import type { Session } from './account'
import { ConnectTv } from './ConnectTv'
import { readLink } from './link'
import { MyAccount } from './MyAccount'
import { NewPassword } from './NewPassword'
import { SignIn } from './SignIn'
import { keepSession, keptSession } from './sessionKept'

const accountMeta = (t: Dictionary) => t.account.meta

/**
 * The page `account/`: signs in or creates an account, then shows it; signs
 * in the TV whose QR code opened it; chooses a new password from an email.
 */
export function AccountApp() {
  return (
    <LanguageProvider meta={accountMeta}>
      <ReactLenis root options={scrollOptions} />
      <Nav account />
      <main>
        <Steps />
      </main>
      <Footer page="account" />
    </LanguageProvider>
  )
}

function Steps() {
  const { t } = useI18n()
  const [link, setLink] = useState(() => readLink(new URL(window.location.href)))
  const [session, setSession] = useState(keptSession)
  const [said, setSaid] = useState<string | null>(null)

  // Another TV scanned, or its address pasted, while the page is open.
  useEffect(() => {
    const reread = () => setLink(readLink(new URL(window.location.href)))
    window.addEventListener('hashchange', reread)
    return () => window.removeEventListener('hashchange', reread)
  }, [])

  const enter = useCallback((next: Session | null) => {
    keepSession(next)
    setSession(next)
    setSaid(null)
  }, [])

  /** What the address asked is done: not again when the page is reloaded. */
  const settle = useCallback(() => {
    window.history.replaceState(null, '', window.location.pathname)
    setLink({ tv: null, resetCode: null, create: false })
  }, [])

  const signOut = useCallback(() => enter(null), [enter])

  if (link.resetCode !== null) {
    return (
      <NewPassword
        code={link.resetCode}
        onSignedIn={(next) => {
          enter(next)
          settle()
        }}
        onAgain={() => {
          enter(null)
          settle()
        }}
      />
    )
  }
  if (!session) {
    return (
      <SignIn creating={link.create} forTv={link.tv !== null} said={said} onSignedIn={enter} />
    )
  }
  if (link.tv) {
    return (
      <ConnectTv
        key={link.tv.id}
        session={session}
        tv={link.tv}
        onOther={signOut}
        onAccount={settle}
        onSignedOut={signOut}
      />
    )
  }
  return (
    <MyAccount
      session={session}
      onChanged={(next) => {
        keepSession(next)
        setSession(next)
      }}
      onSignOut={signOut}
      onRemoved={() => {
        enter(null)
        setSaid(t.account.mine.removed)
      }}
    />
  )
}
