import { DataTexture, FloatType, RGBAFormat } from 'three'
import type { RoomLight } from './surface'

/** The keys of the keyboard on the desk, row by row, as `KeyboardEvent.code`. */
const rows = [
  'Backquote Digit1 Digit2 Digit3 Digit4 Digit5 Digit6 Digit7 Digit8 Digit9 Digit0 Minus Equal Backspace',
  'Tab KeyQ KeyW KeyE KeyR KeyT KeyY KeyU KeyI KeyO KeyP BracketLeft BracketRight Enter',
  'CapsLock KeyA KeyS KeyD KeyF KeyG KeyH KeyJ KeyK KeyL Semicolon Quote Backslash Enter2',
  'ShiftLeft IntlBackslash KeyZ KeyX KeyC KeyV KeyB KeyN KeyM Comma Period Slash ArrowUp ShiftRight',
  'ControlLeft MetaLeft AltLeft Space Space2 Space3 Space4 Space5 Space6 AltRight ControlRight ArrowLeft ArrowDown ArrowRight',
].map((row) => row.split(' '))

const keysPerRow = 14

const slots = new Map(
  rows.flatMap((row, y) => row.map((code, x) => [code, y * keysPerRow + x] as const)),
)

/** What the search screen shows being typed. */
const word = 'AVENGERS'

/** The keyboard on the desk: it lights up as the visitor types on theirs. */
export class Keyboard {
  private readonly lights = new Float32Array(rows.length * keysPerRow * 4)
  private readonly map: DataTexture
  private readonly glows = new Map<number, number>()
  private typed = 0
  private typedAt = 0

  constructor(light: RoomLight) {
    this.map = new DataTexture(this.lights, rows.length * keysPerRow, 1, RGBAFormat, FloatType)
    this.map.needsUpdate = true
    light.keys.value = this.map
  }

  press(code: string): void {
    const slot = slots.get(code === 'Space' ? 'Space3' : code)
    if (slot !== undefined) this.glows.set(slot, 1)
  }

  /** Types the word by itself, one letter after the other. */
  typeWord(now: number): void {
    if (now - this.typedAt < 0.21 || this.typed >= word.length) return
    this.press(`Key${word.charAt(this.typed++)}`)
    this.typedAt = now
  }

  clearWord(): void {
    this.typed = 0
  }

  update(elapsed: number): void {
    if (this.glows.size === 0) return
    for (const [slot, glow] of this.glows) {
      const next = Math.max(0, glow - elapsed * 2.4)
      this.lights.set([1.5 * next, 0.85 * next, 0.25 * next, 1], slot * 4)
      if (next === 0) this.glows.delete(slot)
      else this.glows.set(slot, next)
    }
    this.map.needsUpdate = true
  }
}
