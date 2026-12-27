import {
  type Camera,
  HalfFloatType,
  type Scene,
  Vector2,
  type WebGLRenderer,
  WebGLRenderTarget,
} from 'three'
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js'
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js'
import { ShaderPass } from 'three/addons/postprocessing/ShaderPass.js'
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js'
import { flatVertexShader } from './screen'

/** The print: soft contrast, slightly darker edges, the grain of a film. */
const print = {
  uniforms: { tDiffuse: { value: null }, t: { value: 0 }, k: { value: 1 } },
  vertexShader: flatVertexShader,
  fragmentShader: /* glsl */ `
    uniform sampler2D tDiffuse; uniform float t, k; varying vec2 v;
    vec3 neutral(vec3 c) {
      float s = .76, d = .15, x = min(c.r, min(c.g, c.b)), o = x < .08 ? x - 6.25 * x * x : .04;
      c -= o; float p = max(c.r, max(c.g, c.b)); if (p < s) return c;
      float e = 1. - s, n = 1. - e * e / (p + e - s); c *= n / p;
      return mix(c, vec3(n), 1. - 1. / (d * (p - n) + 1.));
    }
    float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
    void main() {
      vec3 c = texture2D(tDiffuse, v).rgb; vec2 q = v - .5;
      c *= 1. - k * .4 * smoothstep(.12, .62, dot(q, q) * 1.35); c = neutral(max(c, 0.));
      c = mix(c * 12.92, 1.055 * pow(max(c, 0.), vec3(1. / 2.4)) - .055, step(.0031308, c));
      float l = dot(c, vec3(.3, .6, .1));
      c += (h(gl_FragCoord.xy + fract(t) * vec2(719., 337.)) - .5) * (.008 + .015 * k * (1. - l));
      gl_FragColor = vec4(c, 1.);
    }`,
}

/** From the scene to the page: its glow, then its print. */
export class Picture {
  private readonly composer: EffectComposer
  private readonly bloom: UnrealBloomPass
  private readonly print = new ShaderPass(print)
  private readonly target: WebGLRenderTarget

  constructor(renderer: WebGLRenderer, scene: Scene, camera: Camera) {
    this.target = new WebGLRenderTarget(1, 1, {
      type: HalfFloatType,
      // A dense screen already hides the steps of the edges.
      samples: devicePixelRatio > 1 ? 2 : 4,
    })
    this.composer = new EffectComposer(renderer, this.target)
    this.bloom = new UnrealBloomPass(new Vector2(1, 1), 0.4, 0.75, 0.82)
    this.composer.addPass(new RenderPass(scene, camera))
    this.composer.addPass(this.bloom)
    this.composer.addPass(this.print)
  }

  /** The buffer the scene is drawn in: its shaders are compiled for it. */
  get sceneTarget(): WebGLRenderTarget {
    return this.composer.readBuffer
  }

  setSize(width: number, height: number, ratio: number): void {
    this.composer.setPixelRatio(ratio)
    this.composer.setSize(width, height)
    // The glow is blurred: worked out small, it looks the same.
    this.bloom.setSize(width * 0.6, height * 0.6)
  }

  render(elapsed: number, now: number, glow: number, edges: number): void {
    this.bloom.strength = glow
    this.bloom.enabled = glow > 0.01
    if (this.print.uniforms.t) this.print.uniforms.t.value = now
    if (this.print.uniforms.k) this.print.uniforms.k.value = edges
    this.composer.render(elapsed)
  }

  dispose(): void {
    this.bloom.dispose()
    this.print.dispose()
    this.composer.dispose()
    this.target.dispose()
  }
}
