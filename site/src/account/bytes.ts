export type Bytes = Uint8Array<ArrayBuffer>

export const toBase64 = (bytes: Uint8Array): string => btoa(String.fromCharCode(...bytes))

/** Reads base64, the URL form and its missing padding included. */
export function fromBase64(text: string): Bytes {
  const clear = atob(text.replaceAll('-', '+').replaceAll('_', '/'))
  return Uint8Array.from(clear, (letter) => letter.charCodeAt(0))
}

export const toBase64Url = (bytes: Uint8Array): string =>
  toBase64(bytes).replaceAll('+', '-').replaceAll('/', '_')

export const utf8 = (text: string): Bytes => new TextEncoder().encode(text)

export const randomBytes = (length: number): Bytes =>
  crypto.getRandomValues(new Uint8Array(length))
