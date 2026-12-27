import { AccountFailure, type FailureKind } from './failure.ts'

/*
 * The services of Firebase the accounts live on, through REST as the app
 * does (packages/account): no Google script in the page.
 */

const project = 'screen-one'

/** Names the project, opens nothing: firebase/firestore.rules says who may. */
const apiKey = 'AIzaSyDre-sfsOj5kTL5n4yfpP9r9EL50OY0914'

const documents = `projects/${project}/databases/(default)/documents`

export type Json = Readonly<Record<string, unknown>>

export const isJson = (value: unknown): value is Json =>
  typeof value === 'object' && value !== null && !Array.isArray(value)

/** A write of a commit: `path` with `fields`, or its removal. */
export type Write =
  | {
      readonly path: string
      readonly fields: Json
      /** Only these: one named here without a value is removed. */
      readonly mask?: readonly string[]
      /** Only over this version. */
      readonly version?: string | undefined
      /** Only where there is nothing yet. */
      readonly fresh?: true
    }
  | { readonly remove: string }

export interface StoredDocument {
  readonly fields: Json
  readonly version: string | undefined
}

/** Asks `method` of the service that knows the emails and the passwords. */
export function identity(method: string, body: Json, language?: string): Promise<Json> {
  return send(`https://identitytoolkit.googleapis.com/v1/accounts:${method}?key=${apiKey}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      ...(language === undefined ? {} : { 'X-Firebase-Locale': language }),
    },
    body: JSON.stringify(body),
  })
}

/** A new token from the `refreshToken` of a session. */
export async function freshToken(refreshToken: string): Promise<string> {
  const json = await send(`https://securetoken.googleapis.com/v1/token?key=${apiKey}`, {
    method: 'POST',
    body: new URLSearchParams({ grant_type: 'refresh_token', refresh_token: refreshToken }),
  })
  if (typeof json.id_token !== 'string') throw new AccountFailure('unreadable', 'no token')
  return json.id_token
}

/** The document at `path`; null when there is none. */
export async function read(path: string, token: string): Promise<StoredDocument | null> {
  const json = await send(
    `https://firestore.googleapis.com/v1/${documents}/${path}?key=${apiKey}`,
    { headers: { Authorization: `Bearer ${token}` } },
    { missing: true },
  )
  if (json === null) return null
  return {
    fields: isJson(json.fields) ? json.fields : {},
    version: typeof json.updateTime === 'string' ? json.updateTime : undefined,
  }
}

/** Does all of `writes`, or none. */
export async function commit(token: string, writes: readonly Write[]): Promise<void> {
  await send(`https://firestore.googleapis.com/v1/${documents}:commit?key=${apiKey}`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ writes: writes.map(written) }),
  })
}

function written(write: Write): Json {
  if ('remove' in write) return { delete: `${documents}/${write.remove}` }
  return {
    update: { name: `${documents}/${write.path}`, fields: write.fields },
    ...(write.mask ? { updateMask: { fieldPaths: write.mask } } : {}),
    ...(write.fresh
      ? { currentDocument: { exists: false } }
      : write.version === undefined
        ? {}
        : { currentDocument: { updateTime: write.version } }),
  }
}

async function send(url: string, request: RequestInit): Promise<Json>
async function send(
  url: string,
  request: RequestInit,
  options: { readonly missing: true },
): Promise<Json | null>
async function send(
  url: string,
  request: RequestInit,
  options?: { readonly missing: true },
): Promise<Json | null> {
  let response: Response
  try {
    response = await fetch(url, { ...request, credentials: 'omit', cache: 'no-store' })
  } catch {
    // Never the error itself: it may name the request.
    throw new AccountFailure('unreachable')
  }
  if (options?.missing && response.status === 404) return null
  const json: unknown = await response.json().catch(() => null)
  if (!response.ok) throw failureOf(response.status, json)
  if (!isJson(json)) throw new AccountFailure('unreadable', 'not JSON')
  return json
}

const kinds: Readonly<Record<string, FailureKind>> = {
  TOO_MANY_ATTEMPTS_TRY_LATER: 'tooManyRequests',
  QUOTA_EXCEEDED: 'tooManyRequests',
  RESOURCE_EXHAUSTED: 'tooManyRequests',
  EMAIL_EXISTS: 'emailTaken',
  INVALID_EMAIL: 'invalidEmail',
  MISSING_EMAIL: 'invalidEmail',
  INVALID_LOGIN_CREDENTIALS: 'wrongCredentials',
  INVALID_PASSWORD: 'wrongCredentials',
  EMAIL_NOT_FOUND: 'wrongCredentials',
  EXPIRED_OOB_CODE: 'linkExpired',
  INVALID_OOB_CODE: 'linkExpired',
  ALREADY_EXISTS: 'codeUsed',
  TOKEN_EXPIRED: 'signedOut',
  INVALID_ID_TOKEN: 'signedOut',
  INVALID_REFRESH_TOKEN: 'signedOut',
  USER_NOT_FOUND: 'signedOut',
  USER_DISABLED: 'signedOut',
}

function failureOf(status: number, json: unknown): AccountFailure {
  const error = isJson(json) && isJson(json.error) ? json.error : {}
  // « TOO_MANY_ATTEMPTS_TRY_LATER : and why ».
  const code = String(error.message ?? '').split(' ')[0] ?? ''
  const kind =
    kinds[code] ??
    kinds[String(error.status ?? '')] ??
    (status === 429
      ? 'tooManyRequests'
      : status >= 500
        ? 'unreachable'
        : status === 401 || status === 403
          ? 'signedOut'
          : 'unreadable')
  return new AccountFailure(kind, `HTTP ${status} ${code}`)
}
