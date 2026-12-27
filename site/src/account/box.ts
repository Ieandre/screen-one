import { type Bytes, randomBytes, utf8 } from './bytes.ts'

const nonceLength = 12

const aesKey = (key: Bytes) =>
  crypto.subtle.importKey('raw', key, 'AES-GCM', false, ['encrypt', 'decrypt'])

/**
 * Encrypts `clear` with `key`, for `use` only: what is moved elsewhere no
 * longer opens. As `AccountCrypto.seal` of the app.
 */
export async function seal(
  clear: Bytes,
  key: Bytes,
  use: string,
  nonce: Bytes = randomBytes(nonceLength),
): Promise<Bytes> {
  const closed = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv: nonce, additionalData: utf8(use) },
    await aesKey(key),
    clear,
  )
  const box = new Uint8Array(nonceLength + closed.byteLength)
  box.set(nonce)
  box.set(new Uint8Array(closed), nonceLength)
  return box
}

/** Decrypts what `seal` made; null when `key` or `use` is not the one. */
export async function open(box: Bytes, key: Bytes, use: string): Promise<Bytes | null> {
  try {
    const clear = await crypto.subtle.decrypt(
      { name: 'AES-GCM', iv: box.slice(0, nonceLength), additionalData: utf8(use) },
      await aesKey(key),
      box.slice(nonceLength),
    )
    return new Uint8Array(clear)
  } catch (error) {
    if (error instanceof DOMException && error.name === 'OperationError') return null
    throw error
  }
}

/** The four digits both screens show for the pairing `id`. */
export async function codeOf(id: string): Promise<string> {
  const hash = await crypto.subtle.digest('SHA-256', utf8(`screen-one/code/1:${id}`))
  const number = new DataView(hash).getUint32(0) >>> 8
  return String(number % 10000).padStart(4, '0')
}
