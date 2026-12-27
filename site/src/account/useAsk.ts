import { useCallback, useRef, useState } from 'react'
import { useI18n } from '../i18n/context'
import { AccountFailure, type FailureKind } from './failure'

/** Asks the account one thing at a time, and keeps what to say of it. */
export function useAsk(wording: Partial<Record<FailureKind, string>> = {}) {
  const { t } = useI18n()
  const [busy, setBusy] = useState(false)
  const [failure, setFailure] = useState<FailureKind | null>(null)
  const running = useRef(false)

  const ask = useCallback(async (action: () => Promise<void>): Promise<void> => {
    if (running.current) return
    running.current = true
    setBusy(true)
    setFailure(null)
    try {
      await action()
    } catch (error) {
      if (!(error instanceof AccountFailure)) console.error(error)
      setFailure(error instanceof AccountFailure ? error.kind : 'unreadable')
    } finally {
      running.current = false
      setBusy(false)
    }
  }, [])

  return {
    ask,
    busy,
    failure,
    message: failure && (wording[failure] ?? t.account.failures[failure]),
  }
}
