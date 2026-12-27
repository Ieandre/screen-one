import { argon2id } from 'hash-wasm'
import { type Bytes, toBase64Url, utf8 } from './bytes.ts'

/**
 * What a password gives: what the service takes for the password, and what
 * closes the key of the subscriptions. Neither leads back to the other.
 */
export interface AccountKeys {
  readonly signIn: string
  readonly wrap: Bytes
}

/** `email` as the service compares it. */
export const normalized = (email: string): string => email.trim().toLowerCase()

/**
 * The same as `AccountCrypto.keysOf` of the app (packages/account): every
 * constant here is part of what the accounts hold. Never change one.
 */
export async function keysOf(email: string, password: string): Promise<AccountKeys> {
  const salt = await crypto.subtle.digest(
    'SHA-256',
    utf8(`screen-one/account/1:${normalized(email)}`),
  )
  const master = await argon2id({
    password: utf8(password),
    salt: new Uint8Array(salt, 0, 16),
    memorySize: 65536,
    iterations: 3,
    parallelism: 1,
    hashLength: 32,
    outputType: 'binary',
  })
  const key = await crypto.subtle.importKey('raw', new Uint8Array(master), 'HKDF', false, [
    'deriveBits',
  ])
  const derive = async (use: string): Promise<Bytes> =>
    new Uint8Array(
      await crypto.subtle.deriveBits(
        {
          name: 'HKDF',
          hash: 'SHA-256',
          salt: new Uint8Array(0),
          info: utf8(`screen-one/${use}/1`),
        },
        key,
        256,
      ),
    )
  return { signIn: toBase64Url(await derive('sign-in')), wrap: await derive('wrap') }
}
