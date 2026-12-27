import {
  CanvasTexture,
  ExtrudeGeometry,
  Group,
  Mesh,
  MeshBasicMaterial,
} from 'three'
import { SVGLoader } from 'three/addons/loaders/SVGLoader.js'
import { phase } from '../lib/motion'
import { letters } from './letters'
import { tvPlace } from './places'
import type { RoomLight } from './surface'
import { at } from './timeline'

interface Word {
  readonly mesh: Mesh
  readonly face: MeshBasicMaterial
  readonly edge: MeshBasicMaterial
  readonly width: number
}

const glowSize = { width: 768, height: 192 }

/** The flickers of a neon that lights up, one every 90 ms. */
const flickers = [0.7, 0.05, 0.45, 0, 0.9]

/** The name in relief, on each side of the TV, and its glow on the wall. */
export class Sign {
  readonly group = new Group()
  private readonly words = letters.map(createWord)
  private readonly glow = document.createElement('canvas')
  private readonly glowMap: CanvasTexture
  private readonly light: RoomLight

  constructor(light: RoomLight) {
    this.light = light
    this.group.add(...this.words.map((word) => word.mesh))
    this.glow.width = glowSize.width
    this.glow.height = glowSize.height
    this.glowMap = new CanvasTexture(this.glow)
    light.sign.value = this.glowMap
  }

  /** On each side of the TV, or over it on a narrow screen. */
  place(portrait: boolean): void {
    const scale = portrait ? 0.86 : 0.92
    const span = this.words.reduce((sum, word) => sum + word.width * scale, 0.24)
    this.words.forEach(({ mesh, width }, index) => {
      const side = index ? 1 : -1
      const half = (width * scale) / 2
      mesh.scale.set(scale, scale, scale * 0.8)
      mesh.position.set(
        side * (portrait ? span / 2 - half : tvPlace.width / 2 + 0.17 + half),
        portrait ? 2.52 : tvPlace.y,
        0.075,
      )
    })
    this.drawGlow(scale)
  }

  /** It lights up as a neon, then fades out when the wall is needed. */
  update(u: number, since: number): void {
    const shown =
      u < at.leave
        ? 1 - phase(u, 0.08, 0.26)
        : phase(u, at.leave + 0.35, at.leave + 0.8) *
          (1 - phase(u, at.wide + 0.1, at.wide + 0.5))
    let glow = 0
    this.words.forEach(({ mesh, face, edge }, index) => {
      const age = since - 1.15 - index * 0.22
      const on = age < 0 ? 0 : (flickers[Math.floor(age / 0.09)] ?? 1)
      face.color.setScalar(0.05 + 0.93 * on)
      edge.color.setRGB(0.5, 0.46, 0.41).multiplyScalar(0.12 + 0.88 * on)
      face.opacity = edge.opacity = shown
      mesh.visible = shown > 0.01
      glow += 0.34 * on * shown
    })
    this.light.signOn.value = glow
  }

  private drawGlow(scale: number): void {
    const context = this.glow.getContext('2d')
    if (!context) return
    const { width, height } = glowSize
    const reach = this.words.map(
      (word) => Math.abs(word.mesh.position.x) + (word.width * scale) / 2,
    )
    const boxWidth = Math.max(...reach) * 2 + 1
    const boxHeight = boxWidth / 4
    this.light.signBox.value.set(0, this.words[0]?.mesh.position.y ?? tvPlace.y, boxWidth, boxHeight)
    context.shadowColor = 'transparent'
    context.fillStyle = '#000'
    context.fillRect(0, 0, width, height)
    // Only the shadows are wanted: what casts them is drawn out of the canvas.
    const away = 2000
    context.shadowColor = '#fff'
    context.shadowOffsetX = away
    context.fillStyle = '#fff'
    for (const blur of [10, 26, 56]) {
      context.shadowBlur = blur
      for (const word of this.words) {
        const center = width / 2 + (word.mesh.position.x / boxWidth) * width
        const wordWidth = ((word.width * scale) / boxWidth) * width
        const wordHeight = ((0.5 * scale) / boxHeight) * height
        context.fillRect(
          center - wordWidth / 2 - away,
          height / 2 - wordHeight / 2,
          wordWidth,
          wordHeight * 0.9,
        )
      }
    }
    this.glowMap.needsUpdate = true
  }
}

function createWord(outline: string): Word {
  const { paths } = new SVGLoader().parse(
    `<svg xmlns="http://www.w3.org/2000/svg"><path d="${outline}"/></svg>`,
  )
  const geometry = new ExtrudeGeometry(
    paths.flatMap((path) => path.toShapes()),
    { depth: 9, bevelEnabled: true, bevelThickness: 0.9, bevelSize: 0.7, bevelSegments: 3, curveSegments: 14 },
  )
  geometry.scale(0.01, -0.01, 0.01)
  // Turned upside down, the triangles face inwards: swap two of their corners.
  const { position, normal } = geometry.attributes
  if (position && normal) {
    for (const attribute of [position, normal]) {
      for (let i = 0; i < attribute.count; i += 3) {
        const [x, y, z] = [attribute.getX(i), attribute.getY(i), attribute.getZ(i)]
        attribute.setXYZ(i, attribute.getX(i + 2), attribute.getY(i + 2), attribute.getZ(i + 2))
        attribute.setXYZ(i + 2, x, y, z)
      }
    }
  }
  geometry.computeVertexNormals()
  geometry.computeBoundingBox()
  const box = geometry.boundingBox
  const [left, right] = [box?.min.x ?? 0, box?.max.x ?? 0]
  geometry.translate(-(left + right) / 2, -0.364, 0)
  const face = new MeshBasicMaterial({ color: '#000', transparent: true })
  const edge = new MeshBasicMaterial({ color: '#000', transparent: true })
  return { mesh: new Mesh(geometry, [face, edge]), face, edge, width: right - left }
}
