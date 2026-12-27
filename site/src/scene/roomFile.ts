/*
 * Reads assets/room.bin, the geometry of the living room and the light baked
 * on it, written by design/living-room/export.py. A gzip of:
 *   - the size of the header, 4 bytes;
 *   - the header, in JSON;
 *   - for each part, its columns then its triangles, as byte planes.
 */

/** How a part is lit: a light map, the one of the slats, or its vertices. */
type Kind = 'LM' | 'SL' | 'VX' | 'EM'

export interface RoomMaterial {
  readonly name: string
  readonly tex?: string
  readonly tint?: readonly [number, number, number]
  readonly bump?: number
  readonly rmul?: number
  readonly color?: readonly [number, number, number]
  readonly rough?: number
  readonly metal?: number
}

interface PartHeader {
  readonly kind: Kind
  readonly material: RoomMaterial
  readonly node?: string
  readonly vertices: number
  readonly indices: number
  readonly start: number
  /** The bytes of a value, column by column. */
  readonly widths: readonly number[]
  readonly indexWidth: number
  readonly keyed: boolean
  readonly low: readonly [number, number, number]
  readonly step: readonly [number, number, number]
  readonly uvStep: number
}

export interface RoomPart {
  readonly kind: Kind
  readonly material: RoomMaterial
  readonly node: string | undefined
  readonly position: Float32Array<ArrayBuffer>
  /** Four values per vertex, the last one unused: the GPU reads them aligned. */
  readonly normal: Int16Array<ArrayBuffer>
  readonly uv: Float32Array<ArrayBuffer>
  /** Which key of the keyboard a vertex belongs to. */
  readonly key: Uint16Array<ArrayBuffer> | undefined
  readonly lightUv: Uint16Array<ArrayBuffer> | undefined
  /** The light of the house, then of the TV, per vertex. */
  readonly light: readonly [Uint8Array<ArrayBuffer>, Uint8Array<ArrayBuffer>] | undefined
  readonly index: Uint16Array<ArrayBuffer> | Uint32Array<ArrayBuffer>
}

export interface RoomScales {
  readonly room: number
  readonly tv: number
  readonly wallRoom: number
  readonly wallTv: number
}

export interface RoomFile {
  readonly scales: RoomScales
  readonly parts: readonly RoomPart[]
}

export async function readRoom(packed: ReadableStream<Uint8Array<ArrayBuffer>>): Promise<RoomFile> {
  const buffer = await new Response(
    packed.pipeThrough(new DecompressionStream('gzip')),
  ).arrayBuffer()
  const headerSize = new DataView(buffer).getUint32(0, true)
  const header = JSON.parse(
    new TextDecoder().decode(new Uint8Array(buffer, 4, headerSize)),
  ) as { scales: RoomScales; parts: PartHeader[] }
  const bytes = new Uint8Array(buffer, 4 + headerSize)
  return { scales: header.scales, parts: header.parts.map((part) => readPart(part, bytes)) }
}

function readPart(part: PartHeader, bytes: Uint8Array): RoomPart {
  const { kind, vertices: count, widths } = part
  let offset = part.start
  let column = 0

  /**
   * The next column: differences between neighbours, small bytes first. Those
   * of a single byte are modulo 256, as the arrays of bytes they go to.
   */
  const next = (): Int32Array => {
    const width = widths[column++] ?? 0
    const values = new Int32Array(count)
    let value = 0
    for (let i = 0; i < count; i++) {
      let code = 0
      for (let b = 0; b < width; b++) code |= (bytes[offset + b * count + i] ?? 0) << (8 * b)
      value += (code >>> 1) ^ -(code & 1)
      values[i] = value
    }
    offset += width * count
    return values
  }

  const position = new Float32Array(count * 3)
  for (let c = 0; c < 3; c++) {
    const values = next()
    const low = part.low[c] ?? 0
    const step = part.step[c] ?? 0
    for (let i = 0; i < count; i++) position[i * 3 + c] = low + (values[i] ?? 0) * step
  }
  const normal = readNormals(next(), next())
  const uv = interleave(new Float32Array(count * 2), [next(), next()], 2, part.uvStep)
  const key = part.keyed ? Uint16Array.from(next()) : undefined
  const lightUv =
    kind === 'LM' || kind === 'SL'
      ? interleave(new Uint16Array(count * 2), [next(), next()], 2)
      : undefined
  const light =
    kind === 'VX'
      ? ([
          interleave(new Uint8Array(count * 4), [next(), next(), next()], 4),
          interleave(new Uint8Array(count * 4), [next(), next(), next()], 4),
        ] as const)
      : undefined

  // A triangle often meets a vertex for the first time: it is always the
  // next one, so what is written is the distance to it.
  const index = count > 65535 ? new Uint32Array(part.indices) : new Uint16Array(part.indices)
  let fresh = 0
  for (let i = 0; i < part.indices; i++) {
    let code = 0
    for (let b = 0; b < part.indexWidth; b++) {
      code |= (bytes[offset + b * part.indices + i] ?? 0) << (8 * b)
    }
    index[i] = fresh - code
    if (code === 0) fresh++
  }

  return { kind, material: part.material, node: part.node, position, normal, uv, key, lightUv, light, index }
}

function interleave<T extends Float32Array | Uint16Array | Uint8Array>(
  out: T,
  columns: readonly Int32Array[],
  stride: number,
  scale = 1,
): T {
  columns.forEach((values, c) => {
    for (let i = 0; i < values.length; i++) out[i * stride + c] = (values[i] ?? 0) * scale
  })
  return out
}

/** Normals are kept as points of an octahedron unfolded on a square. */
function readNormals(us: Int32Array, vs: Int32Array): Int16Array<ArrayBuffer> {
  const out = new Int16Array(us.length * 4)
  for (let i = 0; i < us.length; i++) {
    const u = (us[i] ?? 0) / 2047
    const v = (vs[i] ?? 0) / 2047
    const z = 1 - Math.abs(u) - Math.abs(v)
    const x = z < 0 ? (1 - Math.abs(v)) * (u < 0 ? -1 : 1) : u
    const y = z < 0 ? (1 - Math.abs(u)) * (v < 0 ? -1 : 1) : v
    const scale = 32767 / Math.hypot(x, y, z)
    out[i * 4] = x * scale
    out[i * 4 + 1] = y * scale
    out[i * 4 + 2] = z * scale
  }
  return out
}
