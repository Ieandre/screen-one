import { type RoomFile, readRoom } from './roomFile'

/** What the worker answers: the room, or why it cannot be read. */
export type RoomAnswer = { readonly room: RoomFile } | { readonly error: string }

const answer = (message: RoomAnswer, transfer: Transferable[] = []) =>
  self.postMessage(message, { transfer })

self.onmessage = async ({ data: packed }: MessageEvent<ArrayBuffer>) => {
  try {
    const room = await readRoom(new Blob([packed]).stream())
    const buffers = room.parts.flatMap((part) =>
      [part.position, part.normal, part.uv, part.key, part.lightUv, ...(part.light ?? []), part.index]
        .filter((array) => array !== undefined)
        .map((array) => array.buffer),
    )
    answer({ room }, buffers)
  } catch (error) {
    answer({ error: String(error) })
  }
}
