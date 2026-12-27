import home from '../../../docs/readme/source/banner-shot.webp'
import films from '../../../docs/readme/screenshots/films.webp'
import grid from '../../../docs/readme/screenshots/grid.webp'
import player from '../../../docs/readme/screenshots/player.webp'
import search from '../../../docs/readme/screenshots/search.webp'
import series from '../../../docs/readme/screenshots/series.webp'
import title from '../../../docs/readme/screenshots/title.webp'
import roomUrl from './assets/room.bin?url'
import type { RoomFile } from './roomFile'
import type { RoomAnswer } from './roomFile.worker'
import type { ScreenName } from './timeline'

const screenUrls: Readonly<Record<ScreenName, string>> = {
  home,
  title,
  series,
  search,
  grid,
  player,
  films,
}

const textureUrls = import.meta.glob<string>('./assets/*.webp', {
  eager: true,
  query: '?url',
  import: 'default',
})

/** The opening shows these; the others arrive while it plays. */
const firstScreens: readonly ScreenName[] = ['home', 'grid']
export const laterScreens: readonly ScreenName[] = ['title', 'series', 'player', 'films', 'search']

export interface Assets {
  readonly room: Promise<RoomFile>
  /** The textures of the room, by file name without its extension. */
  readonly textures: ReadonlyMap<string, Promise<ImageBitmap>>
  readonly screen: (name: ScreenName) => Promise<ImageBitmap>
}

/**
 * Starts loading the living room, before its code has even arrived.
 * [onProgress] follows what the opening waits for, from 0 to 1.
 */
export function loadAssets(signal: AbortSignal, onProgress: (done: number) => void): Assets {
  const names = Object.entries(textureUrls)
  const total = names.length + firstScreens.length + 1
  let done = 0
  const counted = <T>(promise: Promise<T>): Promise<T> => {
    promise.then(
      () => onProgress(++done / total),
      () => undefined, // Whoever awaits the asset handles its failure.
    )
    return promise
  }

  const screens = new Map<ScreenName, Promise<ImageBitmap>>()
  const screen = (name: ScreenName) => {
    const known = screens.get(name)
    if (known) return known
    const loading = loadBitmap(screenUrls[name], signal)
    screens.set(name, loading)
    return loading
  }

  return {
    room: counted(loadRoom(signal)),
    textures: new Map(
      names.map(([path, url]) => [
        path.slice(path.lastIndexOf('/') + 1, -'.webp'.length),
        counted(loadBitmap(url, signal)),
      ]),
    ),
    screen: (() => {
      firstScreens.forEach((name) => counted(screen(name)))
      return screen
    })(),
  }
}

async function load(url: string, signal: AbortSignal): Promise<Response> {
  const response = await fetch(url, { signal })
  if (!response.ok) throw new Error(`A part of the living room is missing (${response.status})`)
  return response
}

/** Decoded away from the page's own thread, colors left as they are. */
async function loadBitmap(url: string, signal: AbortSignal): Promise<ImageBitmap> {
  const response = await load(url, signal)
  return createImageBitmap(await response.blob(), {
    imageOrientation: 'flipY',
    premultiplyAlpha: 'none',
    colorSpaceConversion: 'none',
  })
}

/** Unpacked in a worker: a quarter of a million triangles would freeze the page. */
async function loadRoom(signal: AbortSignal): Promise<RoomFile> {
  const response = await load(roomUrl, signal)
  const packed = await response.arrayBuffer()
  const worker = new Worker(new URL('./roomFile.worker.ts', import.meta.url), { type: 'module' })
  try {
    return await new Promise<RoomFile>((resolve, reject) => {
      signal.addEventListener('abort', () => reject(signal.reason), { once: true })
      worker.onerror = () => reject(new Error('The living room cannot be read'))
      worker.onmessage = ({ data }: MessageEvent<RoomAnswer>) => {
        if ('room' in data) resolve(data.room)
        else reject(new Error(data.error))
      }
      worker.postMessage(packed, [packed])
    })
  } finally {
    worker.terminate()
  }
}
