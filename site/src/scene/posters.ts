import {
  CanvasTexture,
  Color,
  DoubleSide,
  Group,
  InstancedBufferAttribute,
  InstancedMesh,
  MeshBasicMaterial,
  Object3D,
  PlaneGeometry,
  Quaternion,
  SRGBColorSpace,
  Vector3,
} from 'three'
import { lerp, segment, smoothstep } from '../lib/motion'
import { tvPlace } from './places'
import { at, type ScreenName } from './timeline'

type Box = readonly [x: number, y: number, width: number, height: number]

/** The screenshots are measured on a TV of 1920 px. */
const screenshotWidth = 1920

/** Sheets of images cut out of the screenshots, one cell each. */
const posterSheet = { columns: 8, rows: 2, width: 186, height: 278, radius: 11 } as const
const sceneSheet = { columns: 4, rows: 4, width: 448, height: 252, radius: 14 } as const
type Sheet = typeof posterSheet | typeof sceneSheet

/** The posters of the film grid; the third one is selected, and larger. */
const posterCuts: readonly Box[] = Array.from({ length: 16 }, (_, i) =>
  i === 2 ? [538, 224, 202, 303] : [120 + (i % 8) * 213, i > 7 ? 634 : 250, 186, 278],
)

const sceneCuts: readonly (readonly [ScreenName, Box])[] = [
  ['home', [120, 736, 444, 248]],
  ['home', [580, 712, 480, 270]],
  ['home', [1076, 736, 440, 246]],
  ['home', [1552, 736, 366, 206]],
  ['series', [548, 302, 398, 222]],
  ['series', [978, 302, 396, 222]],
  ['series', [1406, 302, 396, 222]],
  ['films', [104, 714, 478, 268]],
  ['films', [600, 736, 440, 246]],
  ['films', [1076, 736, 440, 246]],
  ['films', [1552, 736, 366, 206]],
  ['player', [420, 150, 1180, 664]],
  ['home', [1040, 90, 860, 484]],
  ['films', [700, 90, 1100, 619]],
  ['title', [1060, 40, 860, 484]],
  ['series', [640, 0, 520, 290]],
]

function createSheet({ columns, rows, width, height }: Sheet): CanvasTexture {
  const canvas = document.createElement('canvas')
  canvas.width = columns * width
  canvas.height = rows * height
  const map = new CanvasTexture(canvas)
  map.colorSpace = SRGBColorSpace
  map.anisotropy = 8
  return map
}

function drawCell(map: CanvasTexture, sheet: Sheet, cell: number, picture: ImageBitmap, box: Box) {
  const context = (map.image as HTMLCanvasElement).getContext('2d')
  if (!context) return
  const { columns, width, height, radius } = sheet
  const scale = picture.width / screenshotWidth
  const [x, y, w, h] = box
  context.save()
  context.translate((cell % columns) * width, Math.floor(cell / columns) * height)
  context.beginPath()
  context.roundRect(0, 0, width, height, radius)
  context.clip()
  // The pictures are kept upside down, as the graphics card wants them.
  context.translate(0, height)
  context.scale(1, -1)
  context.drawImage(
    picture,
    x * scale,
    picture.height - (y + h) * scale,
    w * scale,
    h * scale,
    0,
    0,
    width,
    height,
  )
  context.restore()
  map.needsUpdate = true
}

/** Many images of one sheet, drawn at once: each copy knows its cell. */
class Deck {
  readonly mesh: InstancedMesh<PlaneGeometry, MeshBasicMaterial>

  constructor(map: CanvasTexture, sheet: Sheet, width: number, height: number, count: number) {
    const { columns, rows } = sheet
    const geometry = new PlaneGeometry(width, height)
    const cells = new InstancedBufferAttribute(new Float32Array(count * 2), 2)
    for (let i = 0; i < count; i++) {
      const cell = (i * 5) % (columns * rows)
      cells.setXY(i, cell % columns, rows - 1 - Math.floor(cell / columns))
    }
    geometry.setAttribute('cell', cells)
    const material = new MeshBasicMaterial({ map, alphaTest: 0.5, side: DoubleSide })
    material.onBeforeCompile = (shader) => {
      shader.vertexShader = `attribute vec2 cell;\n${shader.vertexShader.replace(
        '#include <uv_vertex>',
        `#include <uv_vertex>\nvMapUv = (uv + cell) / vec2(${columns}., ${rows}.);`,
      )}`
    }
    // Without a key of its own, the second deck would reuse the shader of the
    // first one, and its number of cells.
    material.customProgramCacheKey = () => `deck-${columns}-${rows}`
    this.mesh = new InstancedMesh(geometry, material, count)
    this.mesh.frustumCulled = false
  }

  place(index: number, spot: Object3D, light?: Color): void {
    spot.updateMatrix()
    this.mesh.setMatrixAt(index, spot.matrix)
    if (light) this.mesh.setColorAt(index, light)
  }

  commit(): void {
    this.mesh.instanceMatrix.needsUpdate = true
    if (this.mesh.instanceColor) this.mesh.instanceColor.needsUpdate = true
  }
}

interface Lane {
  readonly y: number
  readonly count: number
  readonly posters: boolean
  /** Which way it slides. */
  readonly way: 1 | -1
}

/** The rows of the wall, open in the middle for the promise. */
const lanes: readonly Lane[] = [
  { y: 0.65, count: 22, posters: true, way: 1 },
  { y: -0.65, count: 22, posters: true, way: -1 },
  { y: 1.12, count: 13, posters: false, way: -1 },
  { y: -1.12, count: 13, posters: false, way: 1 },
  { y: 1.59, count: 22, posters: true, way: 1 },
]

const vault = { arches: 7, perArch: 9 } as const
const wall = { radius: 3.1, sweep: 2.7, center: 4.6 } as const

interface Tile {
  readonly deck: Deck
  /** Its place in the deck, in its lane, and among all the tiles. */
  readonly copy: number
  readonly lane: Lane
  readonly place: number
  readonly order: number
  /** From 0 to 1: how long after the others it moves. */
  readonly delay: number
  /** Its place in the vault, for those the TV throws at the opening. */
  readonly arch: { readonly depth: number; readonly angle: number } | undefined
}

const tunnelCount = 208
const poster = { width: 0.8, height: 1.196 } as const

/**
 * The catalogue. The TV throws posters that hang over the visitor as a vault;
 * they then make a wall all around, with images of films and series; at last
 * everything goes back into the TV. Later on, they line a tunnel.
 */
export class Posters {
  readonly wall = new Group()
  readonly tunnel: Object3D
  private readonly posterMap = createSheet(posterSheet)
  private readonly sceneMap = createSheet(sceneSheet)
  private readonly posterDeck: Deck
  private readonly sceneDeck: Deck
  private readonly tiles: Tile[] = []

  private readonly spot = new Object3D()
  private readonly fromPosition = new Vector3()
  private readonly fromTurn = new Quaternion()
  private readonly shine = new Color()

  constructor(grid: ImageBitmap) {
    posterCuts.forEach((box, cell) => drawCell(this.posterMap, posterSheet, cell, grid, box))
    const count = (posters: boolean) =>
      lanes.reduce((sum, lane) => sum + (lane.posters === posters ? lane.count : 0), 0)
    this.posterDeck = new Deck(this.posterMap, posterSheet, poster.width, poster.height, count(true))
    this.sceneDeck = new Deck(this.sceneMap, sceneSheet, 1, 0.5625, count(false))
    this.wall.add(this.posterDeck.mesh, this.sceneDeck.mesh)
    this.tunnel = this.createTunnel()
    this.createTiles()
  }

  /** Cuts the images of films and series out of the screenshots. */
  drawScenes(screens: ReadonlyMap<ScreenName, ImageBitmap>): void {
    sceneCuts.forEach(([name, box], cell) => {
      const picture = screens.get(name)
      if (picture) drawCell(this.sceneMap, sceneSheet, cell, picture, box)
    })
  }

  /** [since] is the time since the TV came on, and [tint] the light it throws. */
  update(u: number, since: number, now: number, portrait: boolean, tint: Color): void {
    const { spot } = this
    for (const tile of this.tiles) {
      let size = 0
      let light = 1
      if (tile.arch) {
        const { depth, angle } = tile.arch
        const born =
          1 -
          (1 -
            segment(
              since,
              0.5 + tile.delay * 0.9 + depth * 0.5,
              2.3 + tile.delay * 1.2 + depth * 0.8,
            )) **
            3
        const along = (depth + now * 0.013) % 1
        const ends = Math.min(segment(along, 0, 0.1), 1 - segment(along, 0.88, 1))
        const turned = angle - (1 - born) * 2.2
        spot.rotation.order = 'ZXY'
        spot.position.set(
          Math.cos(turned) * 3.55 * born,
          lerp(tvPlace.y, 1.74, born) +
            Math.abs(Math.sin(angle)) ** 0.62 * born +
            Math.sin(now * 0.6 + tile.order) * 0.022 * born,
          lerp(tvPlace.z + 0.03, (portrait ? 3 : 1.45) + along * (portrait ? 5 : 6.6), born),
        )
        spot.rotation.set(
          0.62 * born + (1 - born) * 3,
          (1 - born) * 2,
          (angle - Math.PI / 2) * 0.55 * born,
        )
        size = 0.62 * lerp(1, ends, born) * Math.min(1, born * 1.6)
        light = lerp(1.7, 1.15, along) + (1 - born) * 0.8
      }

      const into = smoothstep(segment(u, 0.1 + tile.delay * 0.2, 0.46 + tile.delay * 0.24))
      if (into > 0) {
        const { angle, size: wallSize } = this.toWall(tile, into, u, now, portrait)
        size = lerp(size, wallSize, into)
        light = lerp(light, 1.25 - Math.abs(angle) * 0.35, into)
      }

      // Back into the TV, whirling, the nearest images first.
      const x = spot.position.x
      const y = spot.position.y - tvPlace.y
      const distance = Math.hypot(x, y)
      const start = at.gather + 0.14 + distance * 0.035 + tile.delay * 0.08
      const pulled = segment(u, start, start + 0.32) ** 3
      if (pulled > 0) {
        const angle = Math.atan2(y, x) + pulled * 2.6
        const left = distance * (1 - pulled)
        spot.position.set(
          Math.cos(angle) * left,
          tvPlace.y + Math.sin(angle) * left,
          lerp(spot.position.z, tvPlace.z + 0.02, pulled),
        )
        spot.rotateZ(pulled * 2.6)
        size *= (1 - pulled) ** 0.6
        light += pulled * 1.6
      }

      spot.scale.setScalar(Math.max(0.0001, size))
      this.shine.setScalar(1).lerp(tint, 0.22 * (1 - into)).multiplyScalar(light)
      tile.deck.place(tile.copy, spot, this.shine)
    }
    this.posterDeck.commit()
    this.sceneDeck.commit()
  }

  dispose(): void {
    this.posterDeck.mesh.dispose()
    this.sceneDeck.mesh.dispose()
  }

  /** Brings [spot] to its place in the wall, whose rows slide endlessly. */
  private toWall(tile: Tile, into: number, u: number, now: number, portrait: boolean) {
    const { spot, fromPosition, fromTurn } = this
    const { lane } = tile
    const scale = portrait ? 1.12 : 1
    const slid = (tile.place + 0.5) / lane.count + lane.way * (now * 0.006 + u * 0.05)
    const share = slid - Math.floor(slid)
    const angle = (share - 0.5) * wall.sweep
    // Those that do not come from the vault come from behind the wall.
    const radius = wall.radius + (tile.arch ? 0 : (1 - into) * 2.5)
    fromPosition.copy(spot.position)
    fromTurn.copy(spot.quaternion)
    spot.position.set(
      Math.sin(angle) * radius,
      tvPlace.y + lane.y * scale,
      wall.center - Math.cos(angle) * radius,
    )
    spot.rotation.set(0, -angle, 0)
    if (tile.arch) {
      spot.position.lerp(fromPosition, 1 - into)
      spot.position.z += Math.sin(Math.PI * into) * 0.5
      spot.quaternion.slerp(fromTurn, 1 - into)
    }
    const ends = Math.min(segment(share, 0, 0.05), 1 - segment(share, 0.95, 1))
    return { angle, size: (lane.posters ? 0.415 : 0.62) * scale * ends }
  }

  private createTiles(): void {
    let posters = 0
    let scenes = 0
    for (const lane of lanes) {
      for (let place = 0; place < lane.count; place++) {
        const copy = lane.posters ? posters++ : scenes++
        const row = Math.floor(copy / vault.perArch)
        const column = (copy % vault.perArch) + (row % 2 ? 0.75 : 0.25)
        const order = this.tiles.length
        this.tiles.push({
          deck: lane.posters ? this.posterDeck : this.sceneDeck,
          copy,
          lane,
          place,
          order,
          delay: (order * 0.618) % 1,
          arch:
            lane.posters && copy < vault.arches * vault.perArch
              ? {
                  depth: row / vault.arches,
                  angle: Math.PI * (0.06 + (0.88 * column) / vault.perArch),
                }
              : undefined,
        })
      }
    }
  }

  private createTunnel(): Object3D {
    const deck = new Deck(this.posterMap, posterSheet, poster.width, poster.height, tunnelCount)
    const { spot } = this
    for (let i = 0; i < tunnelCount; i++) {
      const angle = i * 2.39996
      const radius = 1.25 + 3.4 * Math.sqrt((i * 0.618) % 1)
      const x = Math.cos(angle) * radius
      const y = Math.sin(angle) * radius
      spot.position.set(x, tvPlace.y + y, -2.2 - (i / tunnelCount) * 29)
      spot.rotation.set(y * 0.13, -x * 0.2, Math.sin(i) * 0.1)
      spot.scale.setScalar(0.75 + ((i * 0.37) % 1) * 0.8)
      deck.place(i, spot)
    }
    spot.rotation.set(0, 0, 0)
    deck.commit()
    return deck.mesh
  }
}
