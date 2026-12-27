import {
  AdditiveBlending,
  BufferAttribute,
  BufferGeometry,
  CanvasTexture,
  Color,
  FogExp2,
  LinearFilter,
  Mesh,
  MeshBasicMaterial,
  PerspectiveCamera,
  PlaneGeometry,
  Points,
  PointsMaterial,
  Raycaster,
  RepeatWrapping,
  Scene,
  ShaderMaterial,
  SRGBColorSpace,
  Texture,
  Vector2,
  WebGLRenderer,
} from 'three'
import type { Dictionary } from '../i18n/types'
import type { Device } from '../lib/devices'
import { clamp, easeOut, lerp, phase, segment } from '../lib/motion'
import { type Assets, laterScreens } from './assets'
import { disposeTree } from './dispose'
import {
  Drawing,
  downloaderCode,
  drawingDuration,
  macWarning,
  pointer as drawPointer,
  windowsWarning,
} from './drawings'
import { Keyboard } from './keyboard'
import { Overlay, type OverlayElements } from './overlay'
import { follow, type View } from './path'
import { Picture } from './picture'
import { detailLayer, macScreen, pcScreen, tvPlace } from './places'
import { Posters } from './posters'
import { QualityWatch } from './quality'
import { Remote } from './remote'
import { Room } from './room'
import type { RoomFile } from './roomFile'
import { createRoute, type Route } from './route'
import { flatVertexShader, Screen } from './screen'
import { Sign } from './sign'
import { createRoomLight } from './surface'
import { at, type ScreenName, screenTints, stopAt, stops } from './timeline'
import { TvLight } from './tvLight'

export interface Stage extends OverlayElements {
  /** The whole visit, as tall as its scroll; the stage stays pinned in it. */
  readonly visit: HTMLElement
  readonly stage: HTMLElement
  readonly canvas: HTMLCanvasElement
}

interface Options {
  readonly install: Dictionary['install']
  readonly downloaderCode: string
  readonly device: Device
  readonly signal: AbortSignal
  /** The visitor reached another screen of the app, by its index in `stops`. */
  readonly onStop: (index: number) => void
  /** The graphics card gave up. */
  readonly onLost: () => void
}

/** What the TV shows by itself, during the opening then beside the promise. */
const openingReel: readonly ScreenName[] = ['home', 'title', 'player', 'series']
const promiseReel: readonly ScreenName[] = ['home', 'player', 'series', 'title']

const mostPixels = 1.9e6
const glowStrength = 0.14
const background = '#050507'

/**
 * The living room of the visitor, in the evening, lit by the TV. The scroll
 * moves the camera; everything else follows it.
 */
export class LivingRoom {
  private readonly stage: Stage
  private readonly options: Options
  private readonly renderer: WebGLRenderer
  private readonly scene = new Scene()
  private readonly fog = new FogExp2(background, 0)
  private readonly camera = new PerspectiveCamera(36, 1, 0.05, 60)
  private readonly overlay: Overlay
  private readonly quality = new QualityWatch()

  private readonly light = createRoomLight()
  private readonly room: Room
  private readonly sign: Sign
  private readonly remote: Remote
  private readonly keyboard: Keyboard
  private readonly posters: Posters
  private readonly picture: Picture

  private readonly pictures = new Map<ScreenName, Texture>()
  private readonly tv: Screen
  private readonly pc: Screen
  private readonly tvLight: TvLight
  private readonly drawings: Readonly<Record<Device, Drawing>>
  private readonly cursor: Mesh
  private readonly halo: Mesh<PlaneGeometry, ShaderMaterial>
  private readonly dust: Points<BufferGeometry, PointsMaterial>
  private readonly stars: Points<BufferGeometry, PointsMaterial>

  private width = 1
  private height = 1
  private portrait = false
  private route: Route = createRoute(1, false)
  private device: Device

  private frameRequest = 0
  private frames = 0
  private previous = 0
  /** Seconds of life, seconds since the TV came on. */
  private now = 0
  private since = 0
  private scrolled = window.scrollY
  private stop = 0
  private promiseSince = 0
  private readonly tint = new Color(screenTints.home)
  private readonly tintGoal = new Color()
  private readonly pale = new Color('#d8d8dc')

  private readonly pointer = { x: 0, y: 0, smoothX: 0, smoothY: 0 }
  private readonly noHover = window.matchMedia('(hover: none)')
  private readonly raycaster = new Raycaster()

  /** The camera in front of the devices, and its flight between two of them. */
  private readonly deviceView: View
  private flight: { readonly from: View; readonly start: number } | undefined
  private readonly seen: View = [0, 0, 0, 0, 0, 0, 36, 0, 0]
  private drawingSince = 0
  private installing = false
  private cityBlur = 0

  static async open(stage: Stage, assets: Assets, options: Options): Promise<LivingRoom> {
    const names = [...assets.textures.keys()]
    const [file, home, grid, ...bitmaps] = await Promise.all([
      assets.room,
      assets.screen('home'),
      assets.screen('grid'),
      ...assets.textures.values(),
      document.fonts.load("600 40px 'Inter Tight Variable'"),
    ])
    options.signal.throwIfAborted()
    const textures = new Map(
      names.map((name, index) => [name, roomTexture(name, bitmaps[index] as ImageBitmap)]),
    )
    const livingRoom = new LivingRoom(stage, options, file, textures, home, grid)
    try {
      await livingRoom.warmUp()
      options.signal.throwIfAborted()
    } catch (error) {
      livingRoom.dispose()
      throw error
    }
    livingRoom.start()
    livingRoom.loadOtherScreens(assets).catch((error: unknown) => {
      // The TV goes on with the screens it has.
      if (!options.signal.aborted) console.warn('Some screens of the app are missing', error)
    })
    return livingRoom
  }

  private constructor(
    stage: Stage,
    options: Options,
    file: RoomFile,
    textures: ReadonlyMap<string, Texture>,
    home: ImageBitmap,
    grid: ImageBitmap,
  ) {
    this.stage = stage
    this.options = options
    this.device = options.device
    this.overlay = new Overlay(stage)
    this.renderer = new WebGLRenderer({
      canvas: stage.canvas,
      antialias: false,
      powerPreference: 'high-performance',
      // A computer without a graphics card would draw this too slowly.
      failIfMajorPerformanceCaveat: true,
    })
    this.scene.background = new Color(background)
    this.scene.fog = this.fog
    this.camera.layers.enable(detailLayer)
    this.raycaster.layers.set(detailLayer)

    this.room = new Room(file, textures, this.light)
    this.sign = new Sign(this.light)
    this.remote = new Remote(this.light)
    this.keyboard = new Keyboard(this.light)
    this.posters = new Posters(grid)
    this.room.group.add(this.sign.group, this.remote.group)
    this.scene.add(this.room.group, this.posters.wall, this.posters.tunnel)

    const homePicture = screenTexture(home)
    const gridPicture = screenTexture(grid)
    this.pictures.set('home', homePicture).set('grid', gridPicture)
    this.tv = new Screen(tvPlace.width, tvPlace.height, homePicture)
    this.tv.open = 0
    this.tv.mesh.position.set(0, tvPlace.y, tvPlace.z)
    this.tv.mesh.renderOrder = 5
    this.scene.add(this.tv.mesh)
    this.tvLight = new TvLight(this.tv, this.light)

    const { install } = options
    this.drawings = {
      tv: new Drawing(downloaderCode(install, options.downloaderCode)),
      pc: new Drawing(windowsWarning(install)),
      mac: new Drawing(macWarning(install)),
    }
    this.pc = new Screen(pcScreen.width, pcScreen.height, gridPicture)
    this.pc.mesh.position.set(0, 1.17, -0.103)
    const mac = new Screen(macScreen.width, macScreen.height, this.drawings.mac.map)
    mac.mesh.position.set(0, 0.165, 0.0025)
    this.cursor = createCursor()
    this.room.pc.add(this.pc.mesh, this.cursor)
    this.room.macLid.add(mac.mesh)

    this.halo = createHalo()
    const speck = createSpeck()
    this.dust = createSpecks(speck, 420, 0.014, () => [
      between(-2.6, 2.6),
      between(0.3, 2.6),
      between(0.4, 5.5),
    ])
    this.stars = createSpecks(speck, 1400, 0.034, () => {
      const angle = between(0, 2 * Math.PI)
      const radius = between(1.2, 7)
      return [Math.cos(angle) * radius, tvPlace.y + Math.sin(angle) * radius, between(-36, -1)]
    })
    this.scene.add(this.halo, this.dust, this.stars)

    // Most of the room never moves.
    this.room.group.traverse((node) => {
      node.updateMatrix()
      node.matrixAutoUpdate = false
    })
    for (const moving of [this.remote.group, this.sign.group]) {
      moving.traverse((node) => {
        node.matrixAutoUpdate = true
      })
    }
    this.cursor.matrixAutoUpdate = true
    if (this.room.computerMouse) this.room.computerMouse.matrixAutoUpdate = true

    this.picture = new Picture(this.renderer, this.scene, this.camera)
    this.measure()
    this.deviceView = [...this.route.devices[this.device]]
  }

  /** The visitor chose another device to install the app on. */
  setDevice(device: Device): void {
    if (device === this.device) return
    this.device = device
    this.flight = { from: [...this.deviceView], start: this.now }
    this.drawingSince = this.now + 0.5
  }

  /** The page changed its language: its words take another place. */
  setLanguage(install: Dictionary['install']): void {
    const seconds = this.installing ? drawingDuration : 0
    this.drawings.tv.replace(downloaderCode(install, this.options.downloaderCode), seconds)
    this.drawings.pc.replace(windowsWarning(install), seconds)
    this.drawings.mac.replace(macWarning(install), seconds)
    this.overlay.measure(this.stage.stage, this.portrait)
  }

  /** The page jumped somewhere: the camera is there at once. */
  land(): void {
    this.scrolled = window.scrollY
  }

  dispose(): void {
    cancelAnimationFrame(this.frameRequest)
    this.picture.dispose()
    this.tvLight.dispose()
    this.posters.dispose()
    this.room.dispose()
    disposeTree(this.scene)
    this.pictures.forEach((picture) => picture.dispose())
    this.renderer.dispose()
  }

  // ------------------------------------------------------------- the start

  /**
   * Compiles every shader and sends every texture before the first frame, so
   * nothing stutters later.
   */
  private async warmUp(): Promise<void> {
    const { renderer, scene, camera } = this
    camera.position.set(0, 1.5, 9)
    camera.lookAt(0, 1, 0)
    camera.updateMatrixWorld()
    this.posters.update(0, 9, 0, this.portrait, this.tint)
    this.sign.update(0, 9)
    renderer.setRenderTarget(this.picture.sceneTarget)
    await renderer.compileAsync(scene, camera)
    renderer.setRenderTarget(null)
    if (this.options.signal.aborted) return

    this.tvLight.update(renderer)
    this.picture.render(0, 0, glowStrength, 1)
    const hidden = [this.posters.wall, this.posters.tunnel, this.sign.group, this.tv.mesh, this.halo, this.dust, this.stars]
    hidden.forEach((node) => (node.visible = false))
    this.room.setLight(1, 1)
    this.room.captureReflections(renderer, scene)
    hidden.forEach((node) => (node.visible = true))
  }

  private start(): void {
    const { signal } = this.options
    const { stage, canvas } = this.stage
    const passive = { passive: true, signal }
    new ResizeObserver((_, observer) => {
      if (signal.aborted) observer.disconnect()
      else if (stage.clientWidth !== this.width || stage.clientHeight !== this.height) this.measure()
    }).observe(stage)
    canvas.addEventListener('webglcontextlost', () => this.options.onLost(), { signal })
    window.addEventListener('pointermove', (event) => this.onPointerMove(event), passive)
    window.addEventListener('keydown', (event) => this.onKeyDown(event), { signal })
    canvas.addEventListener('click', (event) => this.onClick(event), { signal })
    this.scrolled = window.scrollY
    this.previous = performance.now()
    this.frameRequest = requestAnimationFrame(this.frame)
  }

  /** One at a time, so that sending them never delays a frame twice. */
  private async loadOtherScreens(assets: Assets): Promise<void> {
    const bitmaps = new Map<ScreenName, ImageBitmap>()
    for (const name of ['home', ...laterScreens] as const) {
      const bitmap = await assets.screen(name)
      if (this.options.signal.aborted) return
      bitmaps.set(name, bitmap)
      if (this.pictures.has(name) || name === 'films') continue
      const picture = screenTexture(bitmap)
      this.renderer.initTexture(picture)
      this.pictures.set(name, picture)
    }
    this.posters.drawScenes(bitmaps)
  }

  private measure(): void {
    const { stage } = this.stage
    this.width = stage.clientWidth
    this.height = stage.clientHeight
    // The same limit as in Visit.module.css.
    this.portrait = this.width / this.height <= 1.1
    this.route = createRoute(this.width / this.height, this.portrait)
    this.sign.place(this.portrait)
    this.overlay.measure(stage, this.portrait)
    this.resizePicture()
    if (this.frames > 0) mix(this.deviceView, this.route.devices[this.device], 1, this.deviceView)
  }

  private resizePicture(): void {
    const { width, height } = this
    const { scale, mirror } = this.quality.quality
    const full = Math.min(
      devicePixelRatio,
      1.75,
      Math.max(1, Math.sqrt(mostPixels / (width * height))),
    )
    const ratio = full * scale
    this.renderer.setPixelRatio(ratio)
    this.renderer.setSize(width, height, false)
    this.picture.setSize(width, height, ratio)
    this.room.mirror
      .getRenderTarget()
      .setSize(Math.round(width * ratio * mirror), Math.round(height * ratio * mirror))
    this.quality.restart()
  }

  // ------------------------------------------------------------ the visitor

  private readonly atTheTable = () => {
    const u = window.scrollY / this.height
    return u > at.table - 0.2 && u < at.dive - 0.2
  }

  private onPointerMove(event: PointerEvent): void {
    if (event.pointerType !== 'mouse') return
    this.pointer.x = (event.clientX / this.width) * 2 - 1
    this.pointer.y = (event.clientY / this.height) * 2 - 1
    this.stage.canvas.style.cursor = this.keyUnder(event) ? 'pointer' : ''
  }

  private keyUnder(event: MouseEvent) {
    if (!this.atTheTable()) return undefined
    const box = this.stage.canvas.getBoundingClientRect()
    const point = new Vector2(
      ((event.clientX - box.left) / box.width) * 2 - 1,
      1 - ((event.clientY - box.top) / box.height) * 2,
    )
    this.raycaster.setFromCamera(point, this.camera)
    const [hit] = this.raycaster.intersectObjects(this.remote.keyMeshes, false)
    return hit && this.remote.keyOf(hit.object)
  }

  private onClick(event: MouseEvent): void {
    const key = this.keyUnder(event)
    if (!key) return
    this.remote.press(key)
    this.goToStop(key === 'left' || key === 'up' ? -1 : 1)
  }

  private onKeyDown(event: KeyboardEvent): void {
    this.keyboard.press(event.code)
    if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey) return
    if ((event.key !== 'ArrowRight' && event.key !== 'ArrowLeft') || !this.atTheTable()) return
    event.preventDefault()
    const right = event.key === 'ArrowRight'
    this.remote.press(right ? 'right' : 'left')
    this.goToStop(right ? 1 : -1)
  }

  private goToStop(step: 1 | -1): void {
    const next = clamp(stopAt(window.scrollY / this.height) + step, 0, stops.length - 1)
    window.scrollTo({ top: (stops[next]?.at ?? 0) * this.height, behavior: 'smooth' })
  }

  // -------------------------------------------------------------- the frame

  private readonly frame = (time: number) => {
    this.frameRequest = requestAnimationFrame(this.frame)
    const elapsed = (time - this.previous) / 1000
    this.previous = time
    if (window.scrollY >= this.stage.visit.offsetHeight) {
      this.quality.restart()
      return
    }
    // A long gap is a pause of the page, such as another tab in front.
    if (elapsed > 0.5) this.quality.restart()
    else if (++this.frames > 60 && this.quality.count(elapsed)) this.resizePicture()
    this.draw(clamp(elapsed, 0, 0.05))
  }

  private draw(elapsed: number): void {
    this.now += elapsed
    this.since += elapsed
    this.scrolled += (window.scrollY - this.scrolled) * (1 - Math.exp(-elapsed * 8))
    if (Math.abs(window.scrollY - this.scrolled) < 0.3) this.scrolled = window.scrollY
    const u = clamp(this.scrolled / this.height, 0, at.end)
    const inTunnel = u >= at.dive && u < at.back

    const opened = Math.min(1, this.since / 1.3)
    const on =
      u < at.gather ? 1 - phase(u, 0.2, 0.42) : phase(u, at.one - 0.27, at.one - 0.08)
    this.tv.open = phase(opened, 0, 1) * on

    const installing = u > at.install - 0.5
    if (installing && !this.installing) this.drawingSince = this.now
    this.installing = installing

    const changing = this.updateScreens(u, elapsed)
    const { house, dark, burst } = this.updateLight(u, elapsed, opened, on)

    // Through the screen, then out of it.
    const through = phase(u, at.dive, at.through - 0.06)
    this.tv.opacity = inTunnel ? 1 - through : 1
    this.tv.mesh.visible = !(inTunnel && through === 1)
    this.room.group.visible = this.halo.visible = this.dust.visible = !inTunnel
    this.posters.tunnel.visible = this.stars.visible = inTunnel
    this.posters.wall.visible = u < at.one
    if (this.posters.wall.visible) {
      this.posters.update(u, this.since, this.now, this.portrait, this.tint)
    }
    this.sign.update(u, this.since)
    this.stars.material.opacity = 0.7 * through
    this.fog.density = inTunnel ? 0.085 : 0

    this.updateCamera(u, house, inTunnel)
    this.updateDesks(u, elapsed)
    this.overlay.update(u, house, dark)

    const tvMoves = changing || opened < 1 || (u > 0.18 && u < at.one + 0.1) || installing
    if (tvMoves || this.frames < 5) this.tvLight.update(this.renderer)
    const glow = this.quality.quality.glow
      ? glowStrength * Math.max(house, inTunnel ? 0.35 * through : 0, burst * 2.4)
      : 0
    this.picture.render(elapsed, this.now, glow, inTunnel ? 1 - through : 1)
  }

  /** What the TV and the computer show. True while the light of the TV changes. */
  private updateScreens(u: number, elapsed: number): boolean {
    let stop = 0
    stops.forEach((entry, index) => {
      const before = stops[index - 1]
      if (before && u > (entry.at + before.at) / 2) stop = index
    })
    if (stop !== this.stop) {
      const onTv = stops[stop]?.place === 'tv' && stops[this.stop]?.place === 'tv'
      if (onTv) this.remote.press(stop > this.stop ? 'right' : 'left')
      this.stop = stop
      this.options.onStop(stop)
    }

    const name = this.tvScreen(u)
    const wanted = name === 'code' ? this.drawings.tv.map : this.pictures.get(name)
    const cut = u > at.dive - 0.1 && u < at.film
    const changing = this.tv.show(wanted ?? this.pictureOf('home'), elapsed, cut)
    this.tintGoal.set(screenTints[name]).lerp(this.pale, 0.35)
    this.tint.lerp(this.tintGoal, 1 - Math.exp(-elapsed * 5))

    // The film left on the TV comes up as the visitor gets to the computer.
    const atDesk = stops[stop]?.place === 'pc' ? stops[stop]?.screen : 'home'
    this.pc.show(
      u > at.back ? this.drawings.pc.map : this.pictureOf(atDesk ?? 'home'),
      elapsed,
      u > at.back,
    )

    const age = this.now - this.drawingSince
    if (this.installing && age < drawingDuration + 0.1) {
      this.drawings[this.device].show(Math.max(0, age))
    }
    return changing
  }

  private tvScreen(u: number): ScreenName | 'code' {
    if (u < at.gather) {
      this.promiseSince = this.now
      return turnOf(openingReel, (this.since - 1.5) / 3.6)
    }
    if (u < at.leave - 0.1) return turnOf(promiseReel, (this.now - this.promiseSince) / 4.5)
    if (u > at.back + 0.45) return 'code'
    if (u > at.film) return 'player'
    const stop = stops[this.stop]
    if (stop?.place === 'tv' || stop?.item === 'follows') return stop.screen
    // The TV gets ready for the cut: the computer dives with the same picture.
    return 'grid'
  }

  private pictureOf(name: ScreenName): Texture {
    const picture = this.pictures.get(name) ?? this.pictures.get('grid')
    if (!picture) throw new Error('The first screens are not loaded')
    return picture
  }

  private updateLight(u: number, elapsed: number, opened: number, on: number) {
    const { light, now, since } = this
    const flickering = since < 0.5 ? 0.6 + 0.4 * Math.sin(since * 60) : 1
    const wake = phase(since, 0, 1.5) * flickering
    const house = Math.max(
      wake * (1 - phase(u, at.dive - 0.3, at.dive)),
      phase(u, at.back, at.back + 0.7),
    )
    const dark = phase(u, at.dark - 0.12, at.wall) * (1 - phase(u, at.leave, at.leave + 0.8))
    // The flash of the TV, once every image is back in it.
    const burst = Math.sin(Math.PI * segment(u, at.one - 0.24, at.one + 0.12)) ** 2
    const alive = 1 + Math.sin(now * 2.1) * 0.03 + Math.sin(now * 5.3) * 0.02
    light.house.value = house * (1 - 0.95 * dark)
    light.screen.value = house * alive * 2.6 * (1 + dark * 0.7 + burst * 2.2)
    light.tvOn.value = house
    this.room.setLight(house * (1 - 0.96 * dark), house * (1 - 0.45 * dark))

    const blur = u > at.back && this.device === 'mac' ? 1 : 0
    this.cityBlur += (blur - this.cityBlur) * (1 - Math.exp(-elapsed * 3))
    this.room.setCityBlur(this.cityBlur)

    const { c, o } = this.halo.material.uniforms
    if (c?.value instanceof Color) c.value.copy(this.tint)
    if (o) {
      const firstLight = u < 1 ? 0.9 * Math.exp(-since * 1.7) * opened : 0
      o.value = firstLight + ((0.03 + 0.07 * house) * opened + burst * 0.35) * on
    }
    this.dust.material.opacity = 0.5 * house * (1 - 0.75 * dark)
    this.dust.position.set(Math.sin(now * 0.11) * 0.2, Math.sin(now * 0.17) * 0.1, 0)
    return { house, dark, burst }
  }

  private updateCamera(u: number, house: number, inTunnel: boolean): void {
    const { camera, pointer, now, seen, route } = this
    this.updateFlight()
    const toDevice = phase(u, at.back, at.install)
    if (u >= at.back) mix(route.tv, this.deviceView, toDevice, seen)
    else follow(inTunnel ? route.tunnel : route.visit, u, seen)

    pointer.smoothX += (pointer.x - pointer.smoothX) * 0.05
    pointer.smoothY += (pointer.y - pointer.smoothY) * 0.05
    const free = this.freedom(u, house, inTunnel, toDevice)
    const [x, y, z, targetX, targetY, targetZ, fov, shiftX, shiftY] = seen
    camera.position.set(x + pointer.smoothX * 0.12 * free, y - pointer.smoothY * 0.06 * free, z)

    // At the opening, the camera comes down into the room, then floats.
    const calm = 1 - phase(u, 0, 0.6)
    if (calm > 0) {
      const landing = 1 - easeOut(segment(this.since, 0, 3.4), 3)
      camera.position.x +=
        (pointer.smoothX * 0.75 + Math.sin(now * 0.23) * 0.16 + landing * 1.3) * calm
      camera.position.y +=
        (-pointer.smoothY * 0.3 + Math.sin(now * 0.31) * 0.05 + landing * 0.75) * calm
      camera.position.z += landing * 1.1 * calm
    }
    camera.fov = fov
    camera.aspect = this.width / this.height
    camera.setViewOffset(
      this.width,
      this.height,
      -shiftX * this.width,
      shiftY * this.height,
      this.width,
      this.height,
    )
    camera.lookAt(targetX, targetY, targetZ)
    if (inTunnel) {
      camera.rotateZ(Math.sin(segment(u, at.through, at.film) * Math.PI * 2) * 0.16)
    }
    camera.updateMatrixWorld()
  }

  /** How much the camera follows the pointer. */
  private freedom(u: number, house: number, inTunnel: boolean, toDevice: number): number {
    if (u >= at.film) return house * toDevice * (this.device === 'tv' ? 1 : 0.25)
    if (inTunnel) {
      return phase(u, at.through, at.through + 0.5) * (1 - segment(u, at.film - 0.6, at.film))
    }
    const inWall = u < at.one ? 2.2 - 1.2 * segment(u, at.gather, at.one) : 1
    return house * segment(u, 0.5, at.wall) * inWall
  }

  /** From one device to another, over the couch. */
  private updateFlight(): void {
    const { flight, deviceView } = this
    if (!flight) return
    const done = phase(this.now - flight.start, 0, 1.7)
    const arc = Math.sin(Math.PI * done)
    mix(flight.from, this.route.devices[this.device], done, deviceView)
    deviceView[1] += arc * 0.22
    deviceView[0] *= 1 - arc * 0.3
    if (done === 1) this.flight = undefined
  }

  /** The remote leaves the table; at the desk, the keyboard and the mouse move. */
  private updateDesks(u: number, elapsed: number): void {
    const { pointer, now } = this
    const lift = phase(u, at.table - 0.6, at.table) * (1 - phase(u, at.couch, at.couch + 0.4))
    this.remote.update(
      this.camera,
      lift,
      { x: pointer.smoothX, y: pointer.smoothY },
      this.portrait,
      now,
      elapsed,
    )

    const screen = stops[this.stop]?.screen
    if (u > at.desk - 0.35 && screen === 'search') this.keyboard.typeWord(now)
    else if (u < at.desk - 0.6 || screen === 'grid') this.keyboard.clearWord()
    this.keyboard.update(elapsed)

    this.cursor.visible = u > at.couch && u < at.dive - 0.35
    if (!this.cursor.visible) return
    const x = this.noHover.matches ? Math.sin(now * 0.8) * 0.6 : pointer.smoothX
    const y = this.noHover.matches ? Math.sin(now * 1.1) * 0.5 : pointer.smoothY
    this.cursor.position.set(x * 0.34 + 0.012, 1.17 - y * 0.18 - 0.012, -0.1)
    this.room.computerMouse?.position.set(y * 0.014, 0, -x * 0.016)
  }
}

/** The one of [reel] shown after [turns]. */
const turnOf = (reel: readonly ScreenName[], turns: number): ScreenName =>
  reel[Math.floor(Math.max(0, turns)) % reel.length] ?? 'home'

const between = (low: number, high: number) => low + Math.random() * (high - low)

function mix(from: View, to: View, t: number, out: View): void {
  for (let i = 0; i < out.length; i++) out[i] = lerp(from[i] ?? 0, to[i] ?? 0, t)
}

/** The colors are read as they are painted; the rest holds numbers. */
const isColor = (name: string) => !/_[nr]$|^(lm|sl)_/.test(name)

function roomTexture(name: string, bitmap: ImageBitmap): Texture {
  const texture = createTexture(bitmap, isColor(name))
  if (name.startsWith('lm_') || name.startsWith('sl_')) {
    texture.generateMipmaps = false
    texture.minFilter = LinearFilter
  } else if (!name.startsWith('city')) texture.wrapS = texture.wrapT = RepeatWrapping
  return texture
}

const screenTexture = (bitmap: ImageBitmap) => createTexture(bitmap, true)

function createTexture(bitmap: ImageBitmap, color: boolean): Texture {
  const texture = new Texture(bitmap)
  texture.flipY = false
  if (color) texture.colorSpace = SRGBColorSpace
  texture.anisotropy = 8
  texture.needsUpdate = true
  return texture
}

/** The light around the TV. */
function createHalo(): Mesh<PlaneGeometry, ShaderMaterial> {
  const material = new ShaderMaterial({
    transparent: true,
    depthWrite: false,
    blending: AdditiveBlending,
    uniforms: { c: { value: new Color() }, o: { value: 0 } },
    vertexShader: flatVertexShader,
    fragmentShader: /* glsl */ `
      uniform vec3 c; uniform float o; varying vec2 v;
      void main() { float d = length((v - .5) * 2.); gl_FragColor = vec4(c * o * pow(max(0., 1. - d), 2.), 1.); }`,
  })
  const halo = new Mesh(new PlaneGeometry(6.4, 4.4), material)
  halo.position.set(0, tvPlace.y, 0.1)
  return halo
}

function createCursor(): Mesh {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 64
  const context = canvas.getContext('2d')
  if (context) drawPointer(context, 6, 6)
  const cursor = new Mesh(
    new PlaneGeometry(0.034, 0.034),
    new MeshBasicMaterial({ map: new CanvasTexture(canvas), transparent: true, depthWrite: false }),
  )
  cursor.renderOrder = 6
  return cursor
}

/** A soft dot, for the dust and the stars. */
function createSpeck(): Texture {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 32
  const context = canvas.getContext('2d')
  if (context) {
    const dot = context.createRadialGradient(16, 16, 0, 16, 16, 16)
    dot.addColorStop(0, '#fff')
    dot.addColorStop(1, 'rgb(255 255 255 / 0)')
    context.fillStyle = dot
    context.fillRect(0, 0, 32, 32)
  }
  return new CanvasTexture(canvas)
}

function createSpecks(
  map: Texture,
  count: number,
  size: number,
  place: () => [number, number, number],
): Points<BufferGeometry, PointsMaterial> {
  const positions = new Float32Array(Array.from({ length: count }, place).flat())
  const geometry = new BufferGeometry()
  geometry.setAttribute('position', new BufferAttribute(positions, 3))
  const material = new PointsMaterial({
    size,
    map,
    transparent: true,
    opacity: 0,
    depthWrite: false,
    blending: AdditiveBlending,
  })
  return new Points(geometry, material)
}
