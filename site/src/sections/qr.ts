import { clamp, easeBrand } from '../lib/motion'

/** The QR code is 25 modules wide, as a version 2 code. */
export const QR_MODULES = 25

/** A dark module of the QR code, and when it appears in its drawing. */
export interface QrModule {
  readonly x: number
  readonly y: number
  /** From 0 to 1: the finder patterns come first, then the rest, corner to corner. */
  readonly at: number
}

/** How long one module takes to appear, in the progress of the drawing. */
const grow = 0.06

function random(seed: number) {
  let state = seed >>> 0
  return () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = state
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

/**
 * A QR code that looks real but reads as nothing, as in the mockups of the
 * app (DECISIONS.md, point 6): its three finder patterns, its timing lines,
 * its alignment pattern, and modules drawn by chance, always the same.
 */
export function fakeQrModules(): QrModule[] {
  const n = QR_MODULES
  const next = random(4821)
  const dark: (boolean | null)[][] = Array.from({ length: n }, () =>
    Array.from({ length: n }, () => null),
  )
  const set = (x: number, y: number, value: boolean) => {
    const row = dark[y]
    if (row && x >= 0 && x < n) row[x] = value
  }

  const finders = [
    [0, 0],
    [n - 7, 0],
    [0, n - 7],
  ] as const
  for (const [ox, oy] of finders) {
    for (let dy = -1; dy <= 7; dy++) {
      for (let dx = -1; dx <= 7; dx++) {
        const ring = Math.max(Math.abs(dx - 3), Math.abs(dy - 3))
        set(ox + dx, oy + dy, ring === 3 || ring <= 1)
      }
    }
  }
  for (let i = 8; i < n - 8; i++) {
    set(i, 6, i % 2 === 0)
    set(6, i, i % 2 === 0)
  }
  for (let dy = -2; dy <= 2; dy++) {
    for (let dx = -2; dx <= 2; dx++) {
      const ring = Math.max(Math.abs(dx), Math.abs(dy))
      set(n - 7 + dx, n - 7 + dy, ring !== 1)
    }
  }

  const inFinder = (x: number, y: number) =>
    finders.some(([ox, oy]) => x >= ox && x < ox + 7 && y >= oy && y < oy + 7)

  const modules: QrModule[] = []
  for (let y = 0; y < n; y++) {
    for (let x = 0; x < n; x++) {
      const known = dark[y]?.[x]
      const isDark = known ?? next() < 0.48
      const chance = next()
      if (!isDark) continue
      const at = inFinder(x, y)
        ? 0.02 + chance * 0.12
        : 0.18 + ((x + y) / (2 * (n - 1))) * 0.62 + chance * 0.14
      modules.push({ x, y, at: Math.min(at, 1 - grow) })
    }
  }
  return modules
}

/**
 * Draws [modules] on [canvas] as far as [progress] goes: each module grows
 * from its center, with the app's curve. A finished module fills its whole
 * place, so two neighbours never show a seam.
 */
export function drawQr(
  canvas: HTMLCanvasElement,
  modules: readonly QrModule[],
  progress: number,
  color: string,
): void {
  const context = canvas.getContext('2d')
  if (!context) return
  const size = canvas.width
  const step = size / QR_MODULES
  context.clearRect(0, 0, size, size)
  context.fillStyle = color
  for (const { x, y, at } of modules) {
    const shown = easeBrand(clamp((progress - at) / grow))
    if (shown <= 0) continue
    if (shown >= 1) {
      const left = Math.floor(x * step)
      const top = Math.floor(y * step)
      context.fillRect(left, top, Math.floor((x + 1) * step) - left, Math.floor((y + 1) * step) - top)
    } else {
      const side = step * shown
      context.fillRect(x * step + (step - side) / 2, y * step + (step - side) / 2, side, side)
    }
  }
}

/** Sizes [canvas] to its place on the page, in device pixels. */
export function fitCanvas(canvas: HTMLCanvasElement): boolean {
  const size = Math.round(canvas.clientWidth * window.devicePixelRatio)
  if (size === canvas.width && size === canvas.height) return false
  canvas.width = size
  canvas.height = size
  return true
}
