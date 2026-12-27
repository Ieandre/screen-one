import { open, seal } from './box.ts'
import { type Bytes, fromBase64, randomBytes, toBase64, utf8 } from './bytes.ts'
import { AccountFailure } from './failure.ts'
import { commit, freshToken, identity, isJson, type Json, read } from './firebase.ts'
import { normalized } from './keys.ts'
import type { TvLink } from './link.ts'
import { slowKeys } from './slowKeys.ts'

/** A browser, or a device, signed in to an account. */
export interface Session {
  readonly userId: string
  readonly email: string
  readonly refreshToken: string
  /** What opens the subscriptions: never sent as it is. */
  readonly vaultKey: string
}

/** A profile of the account, as « Mon compte » shows it. */
export interface AccountProfile {
  readonly id: string
  readonly name: string
  readonly color: number
  /** 0: not a child's; 1: up to 10; 2: up to 12. */
  readonly kid: number
}

/** The fewest characters in a password, as in the app. */
export const passwordMinLength = 10

const parts = ['profiles', 'progress', 'myList', 'choices', 'countries', 'myChannels']

/** The TV stops waiting after ten minutes; the rules refuse more than eleven. */
const pairingLasts = 10 * 60_000

const wrapUse = (userId: string) => `screen-one/wrap/1:${userId}`
const bytesValue = (bytes: Bytes): Json => ({ bytesValue: toBase64(bytes) })

export async function create(email: string, password: string): Promise<Session> {
  return await enter('signUp', email, password)
}

export async function signIn(email: string, password: string): Promise<Session> {
  return await enter('signInWithPassword', email, password)
}

/** Sends the link that chooses another password; says nothing of an unknown email. */
export async function sendPasswordLink(email: string, language: string): Promise<void> {
  try {
    await identity(
      'sendOobCode',
      { requestType: 'PASSWORD_RESET', email: normalized(email) },
      language,
    )
  } catch (error) {
    if (!(error instanceof AccountFailure && error.kind === 'wrongCredentials')) throw error
  }
}

/** The email the link of `code` was sent to. */
export async function emailOfLink(code: string): Promise<string> {
  const { email } = await identity('resetPassword', { oobCode: code })
  if (typeof email !== 'string') throw new AccountFailure('unreadable', 'no email')
  return email
}

/** Chooses `password` with the `code` of the email, then signs in. */
export async function choosePassword(
  code: string,
  email: string,
  password: string,
): Promise<Session> {
  const keys = await slowKeys(email, password)
  await identity('resetPassword', { oobCode: code, newPassword: keys.signIn })
  return await signIn(email, password)
}

/** Changes the password; the other devices have to sign in again. */
export async function changePassword(
  session: Session,
  current: string,
  next: string,
): Promise<Session> {
  const [before, after] = [
    await slowKeys(session.email, current),
    await slowKeys(session.email, next),
  ]
  const { userId, token } = await identify('signInWithPassword', session.email, before.signIn)
  const path = `users/${userId}`
  const wrapped = bytesValue(
    await seal(fromBase64(session.vaultKey), after.wrap, wrapUse(userId)),
  )
  // Closed with both passwords while it changes: cut short at any point, the
  // one the service then takes opens it.
  await commit(token, [{ path, fields: { wrappedNext: wrapped }, mask: ['wrappedNext'] }])
  const changed = signedIn(
    await identity('update', { idToken: token, password: after.signIn, returnSecureToken: true }),
    userId,
  )
  try {
    await commit(changed.token, [
      { path, fields: { wrappedKey: wrapped }, mask: ['wrappedKey', 'wrappedNext'] },
    ])
  } catch (error) {
    console.debug('The change of password is left halfway', error)
  }
  return { ...session, refreshToken: changed.refreshToken }
}

/** Deletes the account and all it holds. */
export async function deleteAccount(session: Session, password: string): Promise<void> {
  const keys = await slowKeys(session.email, password)
  const { userId, token } = await identify('signInWithPassword', session.email, keys.signIn)
  const user = `users/${userId}`
  await commit(token, [
    ...parts.map((part) => ({ remove: `${user}/parts/${part}` })),
    { remove: user },
  ])
  await identity('delete', { idToken: token })
}

/** Leaves the session for the TV of `link`, that alone can open it. */
export async function connectTv(session: Session, link: TvLink): Promise<void> {
  const token = await tokenOf(session)
  const box = await seal(
    utf8(JSON.stringify(session)),
    link.key,
    `screen-one/pairing/1:${link.id}`,
  )
  await commit(token.value, [
    {
      path: `pairings/${link.id}`,
      fields: {
        owner: { stringValue: session.userId },
        box: bytesValue(box),
        expires: {
          timestampValue: new Date(Date.now() + token.ahead + pairingLasts).toISOString(),
        },
      },
      fresh: true,
    },
  ])
}

/** The profiles of the account, in the order they were made; none until a device signs in. */
export async function profilesOf(session: Session): Promise<readonly AccountProfile[]> {
  const token = await tokenOf(session)
  const document = await read(`users/${session.userId}/parts/profiles`, token.value)
  const rows = document && bytesOf(document.fields.rows)
  if (!rows) return []
  const file: unknown = JSON.parse(await unzipped(rows))
  if (!isJson(file) || file.format !== 1 || !Array.isArray(file.rows)) {
    throw new AccountFailure('unreadable', 'profiles')
  }
  return file.rows
    .flatMap((row: unknown) => {
      if (!isJson(row) || !Array.isArray(row.k) || !isJson(row.v)) return []
      const [id] = row.k as unknown[]
      const { name, color, kid, created_at: createdAt } = row.v
      // A deleted profile has no name.
      if (typeof id !== 'string' || typeof name !== 'string') return []
      return [{ id, name, color: Number(color), kid: Number(kid), createdAt: Number(createdAt) }]
    })
    .sort((a, b) => a.createdAt - b.createdAt)
}

// ---------- Who is signed in

interface SignedIn {
  readonly userId: string
  readonly token: string
  readonly refreshToken: string
}

async function enter(method: string, email: string, password: string): Promise<Session> {
  const keys = await slowKeys(email, password)
  const { userId, token, refreshToken } = await identify(method, email, keys.signIn)
  const path = `users/${userId}`
  const document = await read(path, token)
  const session = (key: Bytes): Session => ({
    userId,
    email: normalized(email),
    refreshToken,
    vaultKey: toBase64(key),
  })
  // The second is there when a change of password was cut short.
  for (const name of ['wrappedKey', 'wrappedNext']) {
    const wrapped = document && bytesOf(document.fields[name])
    const key = wrapped && (await open(wrapped, keys.wrap, wrapUse(userId)))
    if (key) return session(key)
  }
  // A new account, or a forgotten password: what the old key closed is lost.
  const key = randomBytes(32)
  await commit(token, [
    {
      path,
      fields: { wrappedKey: bytesValue(await seal(key, keys.wrap, wrapUse(userId))) },
      mask: ['wrappedKey', 'wrappedNext', 'vault'],
      version: document?.version,
    },
  ])
  return session(key)
}

async function identify(method: string, email: string, secret: string): Promise<SignedIn> {
  return signedIn(
    await identity(method, {
      email: normalized(email),
      password: secret,
      returnSecureToken: true,
    }),
  )
}

function signedIn(json: Json, userId = json.localId): SignedIn {
  const { idToken: token, refreshToken } = json
  if (
    typeof userId !== 'string' ||
    typeof token !== 'string' ||
    typeof refreshToken !== 'string'
  ) {
    throw new AccountFailure('unreadable', 'no session')
  }
  keepToken(userId, token)
  return { userId, token, refreshToken }
}

interface Token {
  readonly value: string
  /** How far the clock of the service is ahead of this device's, in ms. */
  readonly ahead: number
  readonly until: number
}

const tokens = new Map<string, Token>()

function keepToken(userId: string, value: string): Token {
  const now = Date.now()
  // Ten minutes less than the hour it lasts.
  const token = { value, ahead: issuedAt(value, now) - now, until: now + 50 * 60_000 }
  tokens.set(userId, token)
  return token
}

/** When the service made `token`, by its own clock: a phone's may be wrong. */
function issuedAt(token: string, otherwise: number): number {
  try {
    const claims: unknown = JSON.parse(
      new TextDecoder().decode(fromBase64(token.split('.')[1] ?? '')),
    )
    return isJson(claims) && typeof claims.iat === 'number' ? claims.iat * 1000 : otherwise
  } catch {
    return otherwise
  }
}

async function tokenOf(session: Session): Promise<Token> {
  const kept = tokens.get(session.userId)
  if (kept && Date.now() < kept.until) return kept
  return keepToken(session.userId, await freshToken(session.refreshToken))
}

// ---------- What the documents hold

function bytesOf(value: unknown): Bytes | null {
  return isJson(value) && typeof value.bytesValue === 'string' ? fromBase64(value.bytesValue) : null
}

const unzipped = (bytes: Bytes): Promise<string> =>
  new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).text()
