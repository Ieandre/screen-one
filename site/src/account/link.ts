import { type Bytes, fromBase64 } from './bytes.ts'

/** What the QR code of a TV holds: its wait, and the key to answer it. */
export interface TvLink {
  readonly id: string
  readonly key: Bytes
}

/** What the address of the page asks for. */
export interface AccountLink {
  /** The TV that shows the QR code scanned. */
  readonly tv: TvLink | null
  /** From the email of a forgotten password: what allows to choose another. */
  readonly resetCode: string | null
  /** Starts on « Créer un compte ». */
  readonly create: boolean
}

export function readLink(address: URL): AccountLink {
  const { searchParams } = address
  return {
    tv: readTv(address.hash),
    resetCode: searchParams.get('mode') === 'resetPassword' ? searchParams.get('oobCode') : null,
    create: searchParams.has('new'),
  }
}

/** `#tv=<32 hexadecimal digits>.<a key of 32 bytes, in base64url>`. */
function readTv(hash: string): TvLink | null {
  const match = /^#tv=([0-9a-f]{32})\.([\w-]{43})$/.exec(hash)
  if (!match?.[1] || !match[2]) return null
  return { id: match[1], key: fromBase64(match[2]) }
}
