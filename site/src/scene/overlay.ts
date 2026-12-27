import { easeOut, lerp, phase, segment } from '../lib/motion'
import { at } from './timeline'

/** The parts of the page laid over the living room. */
export interface OverlayElements {
  readonly tagline: HTMLElement
  /** Shades that keep the words readable. */
  readonly veil: HTMLElement
  readonly side: HTMLElement
  readonly shade: HTMLElement
  readonly promise: HTMLElement
  /** « Tout votre », « abonnement. », then the second sentence. */
  readonly headline: readonly [HTMLElement, HTMLElement, HTMLElement]
  /** What follows the headline. */
  readonly details: readonly HTMLElement[]
  readonly place: HTMLElement
  readonly caption: HTMLElement
  readonly install: HTMLElement
}

/** Where a part of the headline starts from, before it settles in the page. */
interface Start {
  readonly x: number
  readonly y: number
  readonly scale: number
  readonly height: number
}

/**
 * Moves the words with the scroll, by writing to their styles: React does not
 * render again. A style is written only when it changes.
 */
export class Overlay {
  private readonly elements: OverlayElements
  private readonly written = new Map<HTMLElement, Map<string, string>>()
  private starts: readonly Start[] = []
  private portrait = false

  constructor(elements: OverlayElements) {
    this.elements = elements
  }

  /** The first sentence starts as wide as the stage, in its middle. */
  measure(stage: HTMLElement, portrait: boolean): void {
    this.portrait = portrait
    const [first, second] = this.elements.headline
    for (const word of [first, second]) this.write(word, 'transform', 'none')
    const box = stage.getBoundingClientRect()
    const words = [first, second].map((word) => word.getBoundingClientRect())
    const gap = (words[0]?.height ?? 0) * 0.2
    const whole = portrait
      ? Math.max(...words.map((word) => word.width))
      : words.reduce((sum, word) => sum + word.width, gap)
    const scale = ((portrait ? 0.86 : 0.82) * box.width) / whole
    this.starts = words.map((word, index) => {
      const height = word.height * scale
      const left = portrait
        ? (box.width - word.width * scale) / 2
        : (box.width - whole * scale) / 2 + (index ? (whole - word.width) * scale : 0)
      const top = box.height / 2 + (portrait ? (index - 1) * height : -height / 2)
      return {
        x: left - (word.left - box.left),
        y: top - (word.top - box.top),
        scale,
        height,
      }
    })
  }

  update(u: number, house: number, dark: number): void {
    const { elements } = this
    this.fade(elements.tagline, 1 - segment(u, 0, 0.16))
    this.fade(elements.shade, house * 0.9 * (1 - 0.6 * dark))
    this.updatePromise(u)

    const table = segment(u, at.table - 0.3, at.table) * (1 - segment(u, at.couch, at.couch + 0.2))
    const desk =
      segment(u, at.desk - 0.25, at.desk) * (1 - segment(u, at.dive - 0.42, at.dive - 0.22))
    this.fade(elements.place, Math.max(table, desk))
    this.fade(elements.caption, Math.max(table, desk))

    const install = phase(u, at.install - 0.35, at.install)
    this.fade(elements.install, install)
    this.fade(elements.side, install)
  }

  private updatePromise(u: number): void {
    const { veil, promise, headline, details } = this.elements
    const [first, second, answer] = headline
    const away = phase(u, at.leave - 0.02, at.leave + 0.3)
    this.fade(veil, phase(u, at.gather + 0.25, at.one) * (1 - away))
    this.write(promise, 'visibility', u > at.wall - 0.25 && away < 1 ? 'visible' : 'hidden')
    if (away === 1) return

    // On a wide screen, the second word first goes under the first one, then
    // both slide to the side: they never cross.
    const drop = this.portrait ? 0 : phase(u, at.gather - 0.06, at.gather + 0.12)
    const settled = this.portrait
      ? phase(u, at.gather + 0.3, at.gather + 0.58)
      : phase(u, at.gather + 0.06, at.gather + 0.4)
    ;[first, second].forEach((word, index) => {
      const start = this.starts[index]
      if (!start) return
      const shown = easeOut(
        segment(u, at.wall - 0.2 + index * 0.08, at.wall + 0.06 + index * 0.08),
        3,
      )
      const x = lerp(start.x, 0, settled)
      const y = lerp(start.y + drop * (index - 0.5) * start.height, 0, settled)
      this.fade(word, shown * (1 - away))
      this.write(
        word,
        'transform',
        `translate3d(${x.toFixed(2)}px, ${(y + (1 - shown) * 60 - away * 40).toFixed(2)}px, 0) scale(${lerp(start.scale, 1, settled).toFixed(4)})`,
      )
    })
    ;[answer, ...details].forEach((line, index) => {
      const shown = easeOut(
        segment(u, at.one - 0.2 + index * 0.05, at.one + 0.02 + index * 0.05),
        4,
      )
      this.fade(line, shown * (1 - away))
      this.write(
        line,
        'transform',
        `translate3d(0, ${((1 - shown) * 48 - away * 40).toFixed(2)}px, 0)`,
      )
    })
  }

  /** Hidden for good at 0, so that nothing invisible can take the focus. */
  private fade(element: HTMLElement, opacity: number): void {
    this.write(element, 'opacity', opacity.toFixed(3))
    this.write(element, 'visibility', opacity > 0.01 ? 'inherit' : 'hidden')
  }

  private write(element: HTMLElement, property: string, value: string): void {
    let styles = this.written.get(element)
    if (!styles) this.written.set(element, (styles = new Map<string, string>()))
    if (styles.get(property) === value) return
    styles.set(property, value)
    element.style.setProperty(property, value)
  }
}
