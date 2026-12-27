import { Mesh, PlaneGeometry, ShaderMaterial, type Texture } from 'three'

/** What a flat picture needs to be placed in the room. */
export const flatVertexShader = /* glsl */ `
varying vec2 v;
void main() { v = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.); }`

const fadeDuration = 0.45

/** A lit screen, which fades from one picture to the next. */
export class Screen {
  readonly mesh: Mesh<PlaneGeometry, ShaderMaterial>
  readonly material: ShaderMaterial
  private readonly uniforms: {
    a: { value: Texture }
    b: { value: Texture }
    m: { value: number }
    open: { value: number }
    gain: { value: number }
    alpha: { value: number }
  }

  constructor(width: number, height: number, picture: Texture) {
    this.uniforms = {
      a: { value: picture },
      b: { value: picture },
      m: { value: 0 },
      open: { value: 1 },
      gain: { value: 1 },
      alpha: { value: 1 },
    }
    this.material = new ShaderMaterial({
      transparent: true,
      uniforms: this.uniforms,
      vertexShader: flatVertexShader,
      fragmentShader: /* glsl */ `
        uniform sampler2D a, b; uniform float m, open, gain, alpha; varying vec2 v;
        void main() {
          float d = abs(v.y - .5) * 2.; float w = smoothstep(0., 1., m);
          vec3 c = mix(texture2D(a, v).rgb, texture2D(b, (v - .5) * mix(.94, 1., w) + .5).rgb, w);
          float flash = 1. - smoothstep(0., .9, open); c = mix(c, vec3(1.), flash);
          gl_FragColor = vec4(c * gain * step(d, max(open, .004)), alpha);
        }`,
    })
    this.mesh = new Mesh(new PlaneGeometry(width, height), this.material)
  }

  /** Off at 0; a line of light that opens; fully open at 1. */
  set open(value: number) {
    this.uniforms.open.value = value
    this.uniforms.gain.value = value > 0 ? 1 : 0
  }

  set opacity(value: number) {
    this.uniforms.alpha.value = value
  }

  get opacity(): number {
    return this.uniforms.alpha.value
  }

  /** Fades to [picture], or cuts to it. True while its light changes. */
  show(picture: Texture, elapsed: number, cut: boolean): boolean {
    const { a, b, m } = this.uniforms
    if (picture !== b.value) {
      if (m.value > 0.5) a.value = b.value
      b.value = picture
      m.value = 0.001
    }
    if (m.value === 0) return false
    m.value = cut ? 1 : Math.min(1, m.value + elapsed / fadeDuration)
    if (m.value === 1) {
      a.value = b.value
      m.value = 0
    }
    return true
  }
}
