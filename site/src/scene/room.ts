import {
  AdditiveBlending,
  BackSide,
  BufferAttribute,
  BufferGeometry,
  Color,
  CubeCamera,
  CylinderGeometry,
  DoubleSide,
  Group,
  HalfFloatType,
  LinearMipmapLinearFilter,
  Matrix4,
  Mesh,
  MeshBasicMaterial,
  PlaneGeometry,
  type Scene,
  ShaderMaterial,
  SphereGeometry,
  type Texture,
  WebGLCubeRenderTarget,
  type WebGLRenderer,
} from 'three'
import { Reflector } from 'three/addons/objects/Reflector.js'
import { detailLayer } from './places'
import type { RoomFile, RoomPart } from './roomFile'
import { createSurface, type RoomLight, type SurfaceTrait } from './surface'

type Options = Parameters<typeof createSurface>[1]
type Textures = ReadonlyMap<string, Texture>

/** How soft the edge of each cloth is. */
const cloths: Readonly<Record<string, number>> = {
  sofa: 0.7,
  cream: 0.8,
  ochre: 0.6,
  rust: 0.6,
  rug: 0.9,
  curtain: 0.3,
}

/** The objects without a texture of their own. */
const plainObjects: Readonly<Record<string, Options>> = {
  ceramic_vase_01: { tint: '#b9b2a6', rough: 0.32 },
  ceramic_vase_04: { tint: '#8f887d', rough: 0.4 },
  ceramic_vase_03: { tint: '#a89b88', rough: 0.5 },
  hanging_picture_frame_01_artwork: { tint: '#8d7a5e', rough: 0.8 },
  hanging_picture_frame_01: { tint: '#0b0b0c', rough: 0.4 },
  steel: { tint: [2.5, 2.5, 2.6], rough: 0.4, metal: 0.25 },
}

/** What gives light: its color, brighter than white. */
const glowing: Readonly<Record<string, readonly [number, number, number]>> = {
  flame: [5, 3, 1.25],
  fan: [1.364, 1.716, 2.2],
}

/** The living room, as Blender lit it, and what the page moves in it. */
export class Room {
  readonly group = new Group()
  /** Where the screen of each computer stands. */
  readonly pc = new Group()
  readonly macLid = new Group()
  readonly computerMouse: Mesh | undefined
  readonly mirror: Reflector
  private readonly city: ShaderMaterial
  private readonly bulb = new MeshBasicMaterial()
  private readonly glows: { readonly material: MeshBasicMaterial; readonly color: Color }[] = []
  private readonly pane: Mesh
  private environment: WebGLCubeRenderTarget | undefined
  private readonly textures: Textures
  private readonly light: RoomLight

  constructor(file: RoomFile, textures: Textures, light: RoomLight) {
    this.textures = textures
    this.light = light
    let floor: RoomPart | undefined
    for (const part of file.parts) {
      const name = nameOf(part)
      if (name === 'floor') {
        floor = part
        continue
      }
      // The strip light itself stays hidden: only its light is seen.
      if (name === 'under') continue
      const mesh = new Mesh(createGeometry(part), this.createMaterial(part, file))
      if (name === 'cap' || part.node === 'mouse') mesh.layers.set(detailLayer)
      if (part.node === 'mouse') this.computerMouse = mesh
      this.group.add(mesh)
    }
    if (!floor) throw new Error('The living room has no floor')
    this.mirror = this.createFloor(floor, file)
    this.city = this.createCity()
    this.pane = this.createPane()

    const lamp = new Mesh(new SphereGeometry(0.15, 48, 32), this.bulb)
    lamp.position.set(3.5, 1.62, 0.95)
    this.group.add(lamp)

    this.pc.position.set(-3.82, 0, 3.2)
    this.pc.rotation.y = Math.PI / 2
    const mac = new Group()
    mac.position.set(3.88, 0, 3.4)
    mac.rotation.y = -Math.PI / 2
    this.macLid.position.set(0, 0.818, -0.09)
    this.macLid.rotation.x = -0.24
    mac.add(this.macLid)
    this.group.add(this.pc, mac)

    light.env.value = new WebGLCubeRenderTarget(1).texture
  }

  /** What shines by itself: the lamps with the house, the city on its own. */
  setLight(house: number, city: number): void {
    for (const { material, color } of this.glows) material.color.copy(color).multiplyScalar(0.02 + house)
    this.bulb.color.setRGB(2.6, 1.95, 1.3).multiplyScalar(0.02 + house)
    setUniform(this.city, 'gain', 0.03 + 1.15 * city)
  }

  /** The city goes out of focus behind what is near, from 0 to 1. */
  setCityBlur(blur: number): void {
    setUniform(this.city, 'm', blur)
  }

  /** Keeps the room as seen from its middle, for its surfaces to reflect. */
  captureReflections(renderer: WebGLRenderer, scene: Scene): void {
    const target = new WebGLCubeRenderTarget(256, {
      type: HalfFloatType,
      generateMipmaps: true,
      minFilter: LinearMipmapLinearFilter,
    })
    const eye = new CubeCamera(0.05, 60, target)
    eye.position.set(0.2, 1.35, 4.3)
    this.pane.visible = false
    eye.update(renderer, scene)
    this.pane.visible = true
    this.light.env.value = target.texture
    this.environment = target
  }

  dispose(): void {
    this.environment?.dispose()
    this.mirror.dispose()
  }

  private texture(name: string): Texture {
    const texture = this.textures.get(name)
    if (!texture) throw new Error(`The living room has no texture ${name}`)
    return texture
  }

  private createMaterial(part: RoomPart, file: RoomFile) {
    const name = nameOf(part)
    if (part.kind === 'EM') {
      const material = new MeshBasicMaterial()
      this.glows.push({ material, color: new Color(...(glowing[name] ?? [1, 1, 1])) })
      return material
    }
    const traits = this.baked(part, file).traits
    if (name === 'cap') traits.push('KEYS')
    return createSurface(this.light, { ...this.baked(part, file).options, ...this.look(part) }, traits)
  }

  /** The light Blender baked: on a map for the flat parts, else per vertex. */
  private baked(part: RoomPart, file: RoomFile): { options: Options; traits: SurfaceTrait[] } {
    const { scales } = file
    if (part.kind === 'SL') {
      return {
        options: {
          lm0: this.texture('sl_room'),
          lm1: this.texture('sl_tv'),
          s0: scales.wallRoom,
          s1: scales.wallTv,
        },
        traits: ['LIT', 'LIGHT_MAP', 'WALL'],
      }
    }
    const strength = { s0: scales.room, s1: scales.tv }
    if (part.kind === 'VX') return { options: strength, traits: ['LIT'] }
    return {
      options: { ...strength, lm0: this.texture('lm_room'), lm1: this.texture('lm_tv') },
      traits: ['LIT', 'LIGHT_MAP'],
    }
  }

  private look(part: RoomPart): Options {
    const { material } = part
    const name = nameOf(part)
    if (material.tex) {
      const cloth = cloths[name]
      return {
        map: this.texture(material.tex),
        nmap: this.texture(`${material.tex}_n`),
        rmap: this.textures.get(`${material.tex}_r`) ?? null,
        rough: cloth ? 0.95 : 0.72,
        fuzz: cloth ?? 0,
        ...(material.tint && { tint: material.tint }),
        ...(material.bump !== undefined && { bump: material.bump }),
        ...(material.rmul !== undefined && { rmul: material.rmul }),
        ...(name === 'curtain' && { side: DoubleSide }),
      }
    }
    switch (name) {
      case 'mid_century_lounge_chair':
        return {
          map: this.texture('chair'),
          nmap: this.texture('chair_n'),
          rmap: this.texture('chair_r'),
          roughChannel: 'g',
        }
      case 'potted_plant_02_pot':
        return { map: this.texture('pot'), nmap: this.texture('pot_n'), rough: 0.7 }
      case 'potted_plant_02_leaves':
        return { map: this.texture('leaves'), rough: 0.42, side: DoubleSide }
      case 'wooden_bowl_01':
        return { map: this.texture('bowl'), rough: 0.5 }
    }
    return (
      plainObjects[name] ?? {
        ...(material.color && { tint: material.color }),
        ...(material.rough !== undefined && { rough: material.rough }),
        ...(material.metal !== undefined && { metal: material.metal }),
      }
    )
  }

  /** The room really shows in the wood, more or less blurred by its grain. */
  private createFloor(part: RoomPart, file: RoomFile): Reflector {
    const mirror = new Reflector(createGeometry(part).rotateX(Math.PI / 2), {
      textureWidth: 512,
      textureHeight: 512,
      multisample: 0,
      clipBias: 0.002,
    })
    const place = (mirror.material as ShaderMaterial).uniforms.textureMatrix?.value as Matrix4
    const image = mirror.getRenderTarget().texture
    image.generateMipmaps = true
    image.minFilter = LinearMipmapLinearFilter
    this.light.mirror.value = image
    this.light.mirrorAt.value = place
    const { options, traits } = this.baked(part, file)
    ;(mirror.material as ShaderMaterial).dispose()
    mirror.material = createSurface(this.light, { ...options, ...this.look(part) }, [...traits, 'FLOOR'])
    mirror.rotation.x = -Math.PI / 2
    this.group.add(mirror)

    // Our surfaces look the reflection up from places in the room, not in the
    // object: undo the object's own place.
    const draw = mirror.onBeforeRender
    const undo = new Matrix4()
    mirror.onBeforeRender = (...scene) => {
      draw.apply(mirror, scene)
      place.multiply(undo.copy(mirror.matrixWorld).invert())
    }
    return mirror
  }

  private createCity(): ShaderMaterial {
    const radius = 14
    const height = 2 * radius * Math.tan((26 * Math.PI) / 180)
    const material = new ShaderMaterial({
      side: BackSide,
      uniforms: {
        a: { value: this.texture('city') },
        b: { value: this.texture('city_soft') },
        m: { value: 0 },
        gain: { value: 1 },
      },
      vertexShader: /* glsl */ `
        varying vec2 v;
        void main() { v = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.); }`,
      fragmentShader: /* glsl */ `
        uniform sampler2D a, b; uniform float m, gain; varying vec2 v;
        void main() {
          vec2 q = vec2(1. - v.x, v.y);
          vec3 c = mix(texture2D(a, q).rgb, texture2D(b, q).rgb, m);
          gl_FragColor = vec4(c * gain * (1. + 1.6 * smoothstep(.35, 1., max(c.r, c.b))), 1.);
        }`,
    })
    const sky = new Mesh(new CylinderGeometry(radius, radius, height, 64, 1, true, 0, Math.PI), material)
    sky.position.set(4.4, 1.5, 3.65)
    this.group.add(sky)
    return material
  }

  /** The glass of the bay window: only what it reflects. */
  private createPane(): Mesh {
    const material = createSurface(this.light, { tint: '#000', rough: 0.05 })
    material.transparent = true
    material.blending = AdditiveBlending
    material.depthWrite = false
    const pane = new Mesh(new PlaneGeometry(4.5, 2.84), material)
    pane.position.set(4.33, 1.5, 3.65)
    pane.rotation.y = -Math.PI / 2
    this.group.add(pane)
    return pane
  }
}

/** Blender numbers its copies: « black.001 ». */
const nameOf = (part: RoomPart): string => part.material.name.replace(/\.\d+$/, '')

function setUniform(material: ShaderMaterial, name: string, value: number): void {
  const uniform = material.uniforms[name]
  if (uniform) uniform.value = value
}

function createGeometry(part: RoomPart): BufferGeometry {
  const geometry = new BufferGeometry()
  geometry.setAttribute('position', new BufferAttribute(part.position, 3))
  geometry.setAttribute('normal', new BufferAttribute(part.normal, 4, true))
  geometry.setAttribute('uv', new BufferAttribute(part.uv, 2))
  if (part.key) geometry.setAttribute('key', new BufferAttribute(part.key, 1, true))
  if (part.lightUv) geometry.setAttribute('uv2', new BufferAttribute(part.lightUv, 2, true))
  part.light?.forEach((light, index) =>
    geometry.setAttribute(`c${index}`, new BufferAttribute(light, 4, true)),
  )
  geometry.setIndex(new BufferAttribute(part.index, 1))
  return geometry
}
