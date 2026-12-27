/**
 * The motion of the site follows the app's (packages/design_system,
 * shapes.dart): the same curves and durations, so the site moves like the app.
 */

export const clamp = (value: number, min = 0, max = 1): number =>
  Math.min(max, Math.max(min, value))

export const lerp = (from: number, to: number, t: number): number =>
  from + (to - from) * t

/** Where [progress] stands between [start] and [end], from 0 to 1. */
export const segment = (progress: number, start: number, end: number): number =>
  clamp((progress - start) / (end - start))

/** Fast, then slower and slower: the higher [power], the sharper the start. */
export const easeOut = (t: number, power: number): number => 1 - (1 - t) ** power

/** Slow at both ends: how the images of the living room fly. */
export const smoothstep = (t: number): number => t * t * (3 - 2 * t)

/**
 * How far [progress] is between [start] and [end], leaving and arriving
 * without a jolt: the pace of the camera and the lights of the living room.
 */
export function phase(progress: number, start: number, end: number): number {
  const t = segment(progress, start, end)
  return t * t * t * (t * (6 * t - 15) + 10)
}

/**
 * A CSS `cubic-bezier()` timing function, to apply the app's curves to the
 * motions the scroll drives. Solved with Newton's method, then by bisection.
 */
export function cubicBezier(x1: number, y1: number, x2: number, y2: number) {
  const cx = 3 * x1
  const bx = 3 * (x2 - x1) - cx
  const ax = 1 - cx - bx
  const cy = 3 * y1
  const by = 3 * (y2 - y1) - cy
  const ay = 1 - cy - by

  const sampleX = (t: number) => ((ax * t + bx) * t + cx) * t
  const sampleY = (t: number) => ((ay * t + by) * t + cy) * t
  const slopeX = (t: number) => (3 * ax * t + 2 * bx) * t + cx

  const solveX = (x: number): number => {
    let t = x
    for (let i = 0; i < 8; i++) {
      const error = sampleX(t) - x
      if (Math.abs(error) < 1e-6) return t
      const slope = slopeX(t)
      if (Math.abs(slope) < 1e-6) break
      t -= error / slope
    }
    let low = 0
    let high = 1
    t = x
    while (high - low > 1e-7) {
      const value = sampleX(t)
      if (Math.abs(value - x) < 1e-6) return t
      if (x > value) low = t
      else high = t
      t = (low + high) / 2
    }
    return t
  }

  return (x: number): number => (x <= 0 ? 0 : x >= 1 ? 1 : sampleY(solveX(x)))
}

/** The curve of everything that moves or grows in the app. */
export const easeBrand = cubicBezier(0.2, 0.8, 0.2, 1)

/** The glide of the launch curtain: slow, fast, then slow. */
export const easeGlide = cubicBezier(0.65, 0, 0.25, 1)
