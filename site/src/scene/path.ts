/**
 * Where the camera is and how it looks: its position, the point it looks at,
 * its field of view, and how far the picture is shifted, in screen widths and
 * heights, to leave room for the words.
 */
export type View = [
  x: number,
  y: number,
  z: number,
  targetX: number,
  targetY: number,
  targetZ: number,
  fov: number,
  shiftX: number,
  shiftY: number,
]

type Point = readonly [number, number, number]

export interface Pose {
  readonly u: number
  readonly view: View
  /** The camera comes to rest here, instead of passing through. */
  readonly hold: boolean
}

export function view(position: Point, target: Point, fov: number, shiftX = 0, shiftY = 0): View {
  return [...position, ...target, fov, shiftX, shiftY]
}

export const pose = (u: number, seen: View, hold = false): Pose => ({ u, view: seen, hold })

/** Writes in [out] the view at [u] on a smooth curve through [path]. */
export function follow(path: readonly Pose[], u: number, out: View): void {
  const last = path.length - 1
  let index = 0
  while (index < last - 1 && u > (path[index + 1]?.u ?? 0)) index++
  const from = path[index]
  const to = path[index + 1]
  if (!from || !to) return
  const span = to.u - from.u
  const t = Math.min(1, Math.max(0, (u - from.u) / span))
  const t2 = t * t
  const t3 = t2 * t
  const before = path[Math.max(0, index - 1)] ?? from
  const after = path[Math.min(last, index + 2)] ?? to
  for (let c = 0; c < out.length; c++) {
    const a = from.view[c] ?? 0
    const b = to.view[c] ?? 0
    const leaving = from.hold ? 0 : (b - (before.view[c] ?? 0)) / (to.u - before.u)
    const arriving = to.hold ? 0 : ((after.view[c] ?? 0) - a) / (after.u - from.u)
    out[c] =
      (2 * t3 - 3 * t2 + 1) * a +
      (t3 - 2 * t2 + t) * span * leaving +
      (3 * t2 - 2 * t3) * b +
      (t3 - t2) * span * arriving
  }
}
