import {
  HalfFloatType,
  LinearMipmapLinearFilter,
  Mesh,
  NearestFilter,
  OrthographicCamera,
  PlaneGeometry,
  Scene,
  ShaderMaterial,
  type WebGLRenderer,
  WebGLRenderTarget,
} from 'three'
import { disposeTree } from './dispose'
import { flatVertexShader, type Screen } from './screen'
import type { RoomLight } from './surface'

/**
 * The light the TV throws into the room: its picture, very small, for what
 * reflects it, then its average color on the left, in the middle and on the
 * right, which light the room third by third.
 */
export class TvLight {
  private readonly picture = new WebGLRenderTarget(256, 144, {
    type: HalfFloatType,
    depthBuffer: false,
    generateMipmaps: true,
    minFilter: LinearMipmapLinearFilter,
  })
  private readonly tones = new WebGLRenderTarget(3, 1, {
    type: HalfFloatType,
    depthBuffer: false,
    minFilter: NearestFilter,
    magFilter: NearestFilter,
  })
  private readonly pictureScene = new Scene()
  private readonly tonesScene = new Scene()
  private readonly camera = new OrthographicCamera(-0.5, 0.5, 0.5, -0.5, 0, 1)
  private readonly tv: Screen

  constructor(tv: Screen, light: RoomLight) {
    this.tv = tv
    this.pictureScene.add(new Mesh(new PlaneGeometry(1, 1), tv.material))
    this.tonesScene.add(
      new Mesh(
        new PlaneGeometry(1, 1),
        new ShaderMaterial({
          uniforms: { t: { value: this.picture.texture } },
          vertexShader: flatVertexShader,
          fragmentShader: /* glsl */ `
            uniform sampler2D t; varying vec2 v;
            void main() {
              float k = floor(v.x * 3.); vec3 s = vec3(0.); float n = 0.;
              for (int i = 0; i < 16; i++) {
                float x = (float(i) + .5) / 16.; float w = max(0., 1. - abs(x * 2. - k));
                for (int j = 0; j < 9; j++) { s += textureLod(t, vec2(x, (float(j) + .5) / 9.), 4.).rgb * w; n += w; }
              }
              s /= n; float g = dot(s, vec3(.3, .5, .2));
              gl_FragColor = vec4(max(mix(vec3(g), s, 1.45), 0.) * 1.5 + .012, 1.);
            }`,
        }),
      ),
    )
    light.tvMap.value = this.picture.texture
    light.tones.value = this.tones.texture
  }

  /** Only when the picture changes: the light stays between two of them. */
  update(renderer: WebGLRenderer): void {
    const { tv, camera } = this
    const { opacity } = tv
    tv.opacity = 1
    renderer.setRenderTarget(this.picture)
    renderer.render(this.pictureScene, camera)
    renderer.setRenderTarget(this.tones)
    renderer.render(this.tonesScene, camera)
    renderer.setRenderTarget(null)
    tv.opacity = opacity
  }

  dispose(): void {
    this.picture.dispose()
    this.tones.dispose()
    disposeTree(this.pictureScene)
    disposeTree(this.tonesScene)
  }
}
