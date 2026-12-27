import type { Session } from './account.ts'

const storageKey = 'screen-one-session'

/*
 * For this tab only, and gone with it: other pages share the address of the
 * site (GitHub Pages), and what stays in a browser can be read again.
 */

export function keptSession(): Session | null {
  try {
    const kept = sessionStorage.getItem(storageKey)
    return kept === null ? null : (JSON.parse(kept) as Session)
  } catch (error) {
    console.debug('The session cannot be read back', error)
    return null
  }
}

export function keepSession(session: Session | null): void {
  try {
    if (session) sessionStorage.setItem(storageKey, JSON.stringify(session))
    else sessionStorage.removeItem(storageKey)
  } catch (error) {
    console.debug('The session cannot be kept', error)
  }
}
