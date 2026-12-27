import { CanvasTexture, SRGBColorSpace } from 'three'
import type { Dictionary } from '../i18n/types'
import { lerp, phase } from '../lib/motion'

const width = 1280
const height = 720
const ink = '#f5f5f7'
const softInk = 'rgb(245 245 247 / 0.76)'
const champagne = '#e3c07e'
const darkInk = '#0b0b0e'
const surface = '#1d1d22'

type Context = CanvasRenderingContext2D
type Install = Dictionary['install']
type Draw = (context: Context, seconds: number) => void

const font = (size: number, weight = 600) =>
  `${weight} ${size}px 'Inter Tight Variable', system-ui, sans-serif`

/** A screen drawn by hand: what the device shows during the installation. */
export class Drawing {
  readonly map: CanvasTexture
  private readonly context: Context | null
  private draw: Draw

  constructor(draw: Draw) {
    const canvas = document.createElement('canvas')
    canvas.width = width
    canvas.height = height
    this.context = canvas.getContext('2d')
    this.map = new CanvasTexture(canvas)
    this.map.colorSpace = SRGBColorSpace
    this.map.anisotropy = 8
    this.draw = draw
    this.show(0)
  }

  /** Draws it as it is [seconds] after the device was chosen. */
  show(seconds: number): void {
    if (!this.context) return
    this.context.textBaseline = 'middle'
    this.draw(this.context, seconds)
    this.map.needsUpdate = true
  }

  /** Draws it again, in another language. */
  replace(draw: Draw, seconds: number): void {
    this.draw = draw
    this.show(seconds)
  }
}

/** How long the drawings move, in seconds. */
export const drawingDuration = 4

/** On the TV, the Downloader code, typed digit after digit. */
export function downloaderCode(install: Install, code: string): Draw {
  return (context, seconds) => {
    const typed = Math.floor((seconds - 0.7) / 0.19)
    backdrop(context, '#2b2620', darkInk)
    context.fillStyle = softInk
    context.font = font(38, 500)
    centered(context, install.tv.typeCode, width / 2, 210)
    context.font = font(264)
    const step = context.measureText('0').width * 0.985
    const left = width / 2 - (step * code.length) / 2
    ;[...code].forEach((digit, index) => {
      if (index >= typed) return
      context.fillStyle = index === typed - 1 && seconds < 2.3 ? champagne : ink
      centered(context, digit, left + (index + 0.5) * step, 390)
    })
    context.fillStyle = champagne
    context.fillRect(left, 535, step * code.length, 5)
  }
}

/** On the computer, what Windows shows the first time, and where to press. */
export function windowsWarning({ pc: { warning } }: Install): Draw {
  return (context, seconds) => {
    const first = phase(seconds, 1, 1.9)
    const second = phase(seconds, 2.3, 3.1)
    backdrop(context, '#3a6a98', '#12253a')
    panel(context, 240, 130, 800, 460)
    context.fillStyle = ink
    context.font = font(44)
    context.fillText(warning.title, 292, 220)
    context.font = font(28, 500)
    context.fillText(warning.more, 292, 310)
    context.fillRect(292, 330, context.measureText(warning.more).width, 2)
    if (seconds > 2) {
      const right = button(context, 292, 460, warning.allow, seconds > 3.2)
      button(context, right + 20, 460, warning.refuse, false)
    }
    pointer(
      context,
      lerp(lerp(1010, 480, first), 440, second),
      lerp(lerp(640, 316, first), 500, second),
    )
  }
}

/** On the Mac, what its settings show, and where to press. */
export function macWarning({ mac: { warning } }: Install): Draw {
  return (context, seconds) => {
    const moved = phase(seconds, 1, 2)
    backdrop(context, '#a06a86', '#2c1f3d')
    panel(context, 210, 160, 860, 400)
    context.fillStyle = ink
    context.font = font(44)
    context.fillText(warning.title, 262, 246)
    context.fillStyle = softInk
    context.font = font(28, 500)
    wrap(context, warning.text, 400).forEach((line, index) =>
      context.fillText(line, 262, 350 + index * 40),
    )
    const size = buttonWidth(context, warning.allow)
    button(context, 1020 - size, 336, warning.allow, seconds > 2.1)
    pointer(context, lerp(1100, 1020 - size / 2, moved), lerp(660, 378, moved))
  }
}

/** An arrow, drawn at twice its size. */
export function pointer(context: Context, x: number, y: number): void {
  context.save()
  context.translate(x, y)
  context.scale(2, 2)
  const arrow = new Path2D('M0 0l15 11.5-6.6.9L5 19z')
  context.lineWidth = 1.6
  context.strokeStyle = '#050507'
  context.fillStyle = '#fff'
  context.fill(arrow)
  context.stroke(arrow)
  context.restore()
}

function backdrop(context: Context, top: string, bottom: string): void {
  const gradient = context.createRadialGradient(640, 0, 60, 640, 200, 900)
  gradient.addColorStop(0, top)
  gradient.addColorStop(1, bottom)
  context.fillStyle = gradient
  context.fillRect(0, 0, width, height)
}

function panel(context: Context, x: number, y: number, w: number, h: number): void {
  context.fillStyle = surface
  context.beginPath()
  context.roundRect(x, y, w, h, 24)
  context.fill()
}

function centered(context: Context, text: string, x: number, y: number): void {
  context.fillText(text, x - context.measureText(text).width / 2, y)
}

function buttonWidth(context: Context, text: string): number {
  context.font = font(27)
  return context.measureText(text).width + 60
}

/** Draws a button and returns where it ends. */
function button(context: Context, x: number, y: number, text: string, selected: boolean): number {
  const w = buttonWidth(context, text)
  context.fillStyle = selected ? champagne : '#3a3a41'
  context.beginPath()
  context.roundRect(x, y, w, 68, 12)
  context.fill()
  context.fillStyle = selected ? darkInk : ink
  centered(context, text, x + w / 2, y + 35)
  return x + w
}

/** Cuts [text] into lines of [max] at most; a non-breaking space never ends one. */
function wrap(context: Context, text: string, max: number): string[] {
  const lines: string[] = []
  let line = ''
  for (const word of text.split(' ')) {
    const longer = line ? `${line} ${word}` : word
    if (line && context.measureText(longer).width > max) {
      lines.push(line)
      line = word
    } else line = longer
  }
  return [...lines, line]
}
