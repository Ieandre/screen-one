import { type AccountKeys, keysOf } from './keys.ts'

export interface KeysRequest {
  readonly email: string
  readonly password: string
}

/** What the worker answers: the keys, or why there are none. */
export type KeysAnswer = { readonly keys: AccountKeys } | { readonly error: string }

self.onmessage = async ({ data }: MessageEvent<KeysRequest>) => {
  let answer: KeysAnswer
  try {
    answer = { keys: await keysOf(data.email, data.password) }
  } catch (error) {
    answer = { error: String(error) }
  }
  self.postMessage(answer)
}
