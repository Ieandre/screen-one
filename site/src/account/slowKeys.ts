import type { AccountKeys } from './keys.ts'
import type { KeysAnswer, KeysRequest } from './keys.worker.ts'

/** `keysOf`, slow on purpose, away from the page. */
export function slowKeys(email: string, password: string): Promise<AccountKeys> {
  const worker = new Worker(new URL('./keys.worker.ts', import.meta.url), { type: 'module' })
  return new Promise<AccountKeys>((resolve, reject) => {
    worker.onmessage = ({ data }: MessageEvent<KeysAnswer>) =>
      'keys' in data ? resolve(data.keys) : reject(new Error(data.error))
    worker.onerror = (event) => reject(new Error(event.message))
    const request: KeysRequest = { email, password }
    worker.postMessage(request)
  }).finally(() => worker.terminate())
}
