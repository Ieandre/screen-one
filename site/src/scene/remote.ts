import {
  type BufferGeometry,
  type Camera,
  CylinderGeometry,
  Euler,
  ExtrudeGeometry,
  Group,
  type Material,
  Mesh,
  MeshBasicMaterial,
  Quaternion,
  Shape,
  Vector3,
} from 'three'
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js'
import { detailLayer } from './places'
import { createSurface, type RoomLight } from './surface'

export type RemoteKey = 'left' | 'right' | 'up' | 'down' | 'ok'

interface Key {
  readonly mesh: Mesh
  readonly material: ReturnType<typeof createSurface>
  readonly restY: number
  /** How lit it is, from 1 when pressed down to 0. */
  glow: number
}

/** The remote of the TV, on the table, then in the hand of the visitor. */
export class Remote {
  readonly group = new Group()
  private readonly keys = new Map<RemoteKey, Key>()
  private readonly rest: { readonly position: Vector3; readonly turn: Quaternion }
  private readonly hand = new Vector3()
  private readonly turn = new Quaternion()
  private readonly tilt = new Euler()
  private readonly light: RoomLight

  constructor(light: RoomLight) {
    this.light = light
    const { group } = this
    group.position.set(0.1, 0.4255, 3.5)
    group.rotation.y = 0.22
    group.scale.setScalar(1.35)

    const skin = createSurface(light, { tint: '#161618', rough: 0.27 })
    const rubber = createSurface(light, { tint: '#4b4b52', rough: 0.36 })
    const add = (geometry: BufferGeometry, material: Material, x: number, y: number, z: number) => {
      const mesh = new Mesh(geometry, material)
      mesh.position.set(x, y, z)
      group.add(mesh)
      return mesh
    }
    add(new RoundedBoxGeometry(0.05, 0.016, 0.19, 6, 0.0078), skin, 0, 0.008, 0)

    const addKey = (name: RemoteKey, geometry: BufferGeometry, y: number) => {
      const material = createSurface(light, { tint: '#4b4b52', rough: 0.36 })
      const mesh = add(geometry, material, 0, y, -0.05)
      this.keys.set(name, { mesh, material, restY: y, glow: 0 })
    }
    addKey('right', arcGeometry(-Math.PI / 4), 0.0162)
    addKey('up', arcGeometry(Math.PI / 4), 0.0162)
    addKey('left', arcGeometry((3 * Math.PI) / 4), 0.0162)
    addKey('down', arcGeometry((5 * Math.PI) / 4), 0.0162)
    addKey('ok', new CylinderGeometry(0.0088, 0.0088, 0.0024, 40), 0.0172)

    const round = new CylinderGeometry(0.0068, 0.0068, 0.002, 40)
    for (const x of [-0.0125, 0.0125]) for (const z of [-0.013, 0.009]) add(round, rubber, x, 0.0168, z)
    add(new RoundedBoxGeometry(0.0135, 0.0036, 0.036, 6, 0.0017), rubber, 0, 0.0168, 0.041)
    add(
      new CylinderGeometry(0.0018, 0.0018, 0.001, 16),
      new MeshBasicMaterial({ color: '#e3b768' }),
      0,
      0.0163,
      -0.083,
    )

    group.traverse((node) => node.layers.set(detailLayer))
    this.rest = { position: group.position.clone(), turn: group.quaternion.clone() }
  }

  get keyMeshes(): Mesh[] {
    return [...this.keys.values()].map((key) => key.mesh)
  }

  keyOf(mesh: unknown): RemoteKey | undefined {
    for (const [name, key] of this.keys) if (key.mesh === mesh) return name
    return undefined
  }

  press(name: RemoteKey): void {
    const key = this.keys.get(name)
    if (key) key.glow = 1
  }

  /** [lift] takes it from the table, at 0, to the hand in front of [camera], at 1. */
  update(
    camera: Camera,
    lift: number,
    pointer: { readonly x: number; readonly y: number },
    portrait: boolean,
    now: number,
    elapsed: number,
  ): void {
    this.hand
      .set(portrait ? 0 : 0.01, portrait ? -0.1 : -0.135, -0.6 + Math.sin(now * 1.3) * 0.004)
      .applyMatrix4(camera.matrixWorld)
    this.group.position.lerpVectors(this.rest.position, this.hand, lift)
    this.turn
      .setFromEuler(
        this.tilt.set(1.12 + pointer.y * 0.16, 0.26 + pointer.x * 0.22, 0.1 + Math.sin(now * 0.9) * 0.015),
      )
      .premultiply(camera.quaternion)
    this.group.quaternion.slerpQuaternions(this.rest.turn, this.turn, lift)
    this.light.handAt.value.set(-0.16, 0.2, -0.3).applyMatrix4(camera.matrixWorld)
    this.light.handLight.value = 2.6 * lift

    for (const key of this.keys.values()) {
      key.glow = Math.max(0, key.glow - elapsed * 2.6)
      key.mesh.position.y = key.restY - 0.0012 * Math.min(1, key.glow * 2)
      key.material.uniforms.emit?.value.setRGB(1, 0.5, 0.12).multiplyScalar(key.glow * 2.2)
    }
  }
}

/** A quarter of the ring of arrows, from the angle [start]. */
function arcGeometry(start: number): BufferGeometry {
  const quarter = Math.PI / 2
  const shape = new Shape()
  shape.absarc(0, 0, 0.0195, start + 0.03, start + quarter - 0.03, false)
  shape.absarc(0, 0, 0.0102, start + quarter - 0.05, start + 0.05, true)
  return new ExtrudeGeometry(shape, {
    depth: 0.0016,
    bevelEnabled: true,
    bevelSize: 0.0005,
    bevelThickness: 0.0005,
    bevelSegments: 2,
    curveSegments: 20,
  }).rotateX(-quarter)
}
