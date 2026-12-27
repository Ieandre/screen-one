/** What a level of quality keeps, from the best to the lightest. */
export interface Quality {
  /** The part of the pixels that are drawn, on each side. */
  readonly scale: number
  readonly mirror: number
  readonly glow: boolean
}

const levels: readonly Quality[] = [
  { scale: 1, mirror: 0.45, glow: true },
  { scale: 0.82, mirror: 0.35, glow: true },
  { scale: 0.7, mirror: 0.3, glow: false },
  { scale: 0.55, mirror: 0.22, glow: false },
]

/** A frame later than this was missed at 60 frames a second. */
const lateAfter = 0.022
const framesPerCheck = 50
const lateShare = 0.25

/**
 * Watches how smooth the page is, and lowers the quality when the device
 * cannot keep up. When a lower level does not help, as on a phone that saves
 * its battery at 30 frames a second, it goes back up and stays there.
 */
export class QualityWatch {
  private level = 0
  private settled = false
  private frames = 0
  private late = 0
  private time = 0
  private paceBefore = 0

  get quality(): Quality {
    return levels[this.level] ?? { scale: 1, mirror: 0.45, glow: true }
  }

  /** Forgets the frames seen so far, after a pause or a change of size. */
  restart(): void {
    this.frames = this.late = this.time = 0
  }

  /** Counts a frame; true when the quality has just changed. */
  count(elapsed: number): boolean {
    if (this.settled) return false
    this.frames++
    this.time += elapsed
    if (elapsed > lateAfter) this.late++
    if (this.frames < framesPerCheck) return false
    const pace = this.time / this.frames
    const late = this.late / this.frames
    this.restart()

    if (this.paceBefore > 0 && pace > this.paceBefore * 0.92) {
      this.settled = true
      this.level--
      return true
    }
    this.paceBefore = 0
    if (late < lateShare || this.level === levels.length - 1) return false
    this.paceBefore = pace
    this.level++
    return true
  }
}
