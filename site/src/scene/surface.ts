import {
  Color,
  type ColorRepresentation,
  type CubeTexture,
  FrontSide,
  type IUniform,
  Matrix4,
  ShaderMaterial,
  type Side,
  type Texture,
  Vector3,
  Vector4,
} from 'three'

/** What every surface of the room shares: its light and what it reflects. */
export function createRoomLight() {
  return {
    /** The lamps and the city, then the TV. */
    house: { value: 1 },
    screen: { value: 1 },
    tvOn: { value: 1 },
    expo: { value: 1.75 },
    /** The colors of the TV, on its left, its middle and its right. */
    tones: { value: null } as IUniform<Texture | null>,
    tvMap: { value: null } as IUniform<Texture | null>,
    env: { value: null } as IUniform<CubeTexture | Texture | null>,
    /** The glow of the name on the wall: its picture, its strength, its place. */
    sign: { value: null } as IUniform<Texture | null>,
    signOn: { value: 0 },
    signBox: { value: new Vector4(0, 1.42, 6, 1.5) },
    /** What the floor mirrors. */
    mirror: { value: null } as IUniform<Texture | null>,
    mirrorAt: { value: new Matrix4() },
    /** The keys lit on the keyboard. */
    keys: { value: null } as IUniform<Texture | null>,
    /** A soft light on the remote, once in hand. */
    handLight: { value: 0 },
    handAt: { value: new Vector3() },
  }
}

export type RoomLight = ReturnType<typeof createRoomLight>

/*
 * The light of the house is baked in Blender, and the one of the TV too, in
 * three parts (left, middle, right) that take the colors of the picture as it
 * plays. Only the reflections are worked out live.
 */
const vertex = /* glsl */ `
#include <common>
attribute vec2 uv2; attribute vec4 c0, c1; attribute float key;
uniform sampler2D tones; uniform mat4 mirrorAt;
varying vec3 P, N, C0, C1; varying vec2 U, V; varying float K; varying vec4 Q;
varying vec3 T0, T1, T2;
void main() {
  vec4 w = modelMatrix * vec4(position, 1.);
  P = w.xyz; N = mat3(modelMatrix) * normal; U = uv; V = uv2; K = key;
  C0 = c0.rgb; C1 = c1.rgb; Q = mirrorAt * w;
  T0 = texture2D(tones, vec2(1. / 6., .5)).rgb; T1 = texture2D(tones, vec2(.5)).rgb; T2 = texture2D(tones, vec2(5. / 6., .5)).rgb;
  gl_Position = projectionMatrix * viewMatrix * w;
}`

const fragment = /* glsl */ `
#include <common>
uniform sampler2D map, nmap, rmap, lm0, lm1, tvMap, sign, mirror, keys;
uniform samplerCube env;
uniform vec3 tint, emit, handAt; uniform vec4 signBox;
uniform float rough, metal, bump, s0, s1, house, screen, tvOn, signOn, expo, handLight, fuzz, rmul;
varying vec3 P, N, C0, C1; varying vec2 U, V; varying float K; varying vec4 Q;
varying vec3 T0, T1, T2;
const vec3 room0 = vec3(-4.3, 0., 0.), room1 = vec3(4.3, 3.05, 10.9), probe = vec3(.2, 1.35, 4.3);
vec3 around(vec3 r, float lod) {
  vec3 a = (room1 - P) / r, b = (room0 - P) / r, m = max(a, b);
  return textureLod(env, (P + r * min(min(m.x, m.y), m.z) - probe), lod).rgb;
}
vec3 bumped(vec3 n) {
  vec3 dx = dFdx(P), dy = dFdy(P); vec2 ux = dFdx(U), uy = dFdy(U);
  vec3 a = cross(dy, n), b = cross(n, dx), t = a * ux.x + b * uy.x, s = a * ux.y + b * uy.y;
  float k = inversesqrt(max(max(dot(t, t), dot(s, s)), 1e-20));
  vec3 m = texture2D(nmap, U).xyz * 2. - 1.; m.xy *= bump;
  return normalize(t * k * m.x + s * k * m.y + n * m.z);
}
// The TV seen in a surface: where the reflected ray meets it, more or less blurred.
vec3 television(vec3 r, float ro) {
  if (r.z > -.01) return vec3(0.);
  float d = (.137 - P.z) / r.z; vec3 h = P + r * d;
  float soft = .004 + ro * ro * d * .9; vec2 q = vec2(h.x / 2.4, (h.y - 1.42) / 1.35), e = soft / vec2(2.4, 1.35);
  vec2 m = smoothstep(.5 + e, .5 - e, abs(q));
  return textureLod(tvMap, clamp(q + .5, .02, .98), log2(1. + soft * 700.)).rgb * m.x * m.y * min(1., 1.35 / (soft * 2. + .6));
}
void main() {
  vec3 n = normalize(N), o = normalize(cameraPosition - P); if (dot(n, o) < 0. && !gl_FrontFacing) n = -n;
  vec3 g = n, albedo = tint; float ro = rough;
  #ifdef MAP
    albedo *= texture2D(map, U).rgb;
  #endif
  #ifdef RMAP
    ro = clamp(texture2D(rmap, U).ROUGH * rmul, .06, 1.);
  #endif
  #ifdef NMAP
    n = bumped(n);
  #endif
  #ifdef LIT
    #ifdef LIGHT_MAP
      vec3 a = texture2D(lm0, V).rgb, b = texture2D(lm1, V).rgb;
    #else
      vec3 a = C0, b = C1;
    #endif
    a *= a * s0; b *= b * s1;
    vec3 still = a * house, live = (T0 * b.r + T1 * b.g + T2 * b.b) * screen;
    #ifdef NMAP
      vec3 up = normalize(vec3(.1, .8, .5)), tv = normalize(vec3(0., 1.42, .14) - P);
      still *= clamp((dot(n, up) + .5) / (dot(g, up) + .5), .3, 1.8); live *= clamp((dot(n, tv) + .3) / (dot(g, tv) + .3), .2, 2.2);
    #endif
    float open = smoothstep(.0, .05, dot(b, vec3(1.)));
  #else
    vec3 still = around(n, 6.) * 1.5, live = vec3(0.); float open = 1.;
    vec3 l = handAt - P; float dl = dot(l, l); vec3 hv = normalize(l * inversesqrt(dl) + o); float a2 = ro * ro * ro * ro, dh = dot(n, hv), gd = dh * dh * (a2 - 1.) + 1.;
    float glint = handLight * a2 / (gd * gd) * .0028 / (dl * 9. + .16); still += vec3(1., .93, .85) * handLight * max(0., dot(n, l * inversesqrt(dl))) / (dl * 9. + .16);
  #endif
  vec3 light = still + live;
  #ifdef WALL
    vec2 q = (P.xy - signBox.xy) / signBox.zw + .5;
    light += vec3(1., .93, .84) * signOn * texture2D(sign, q).r * step(abs(q.x - .5), .5) * step(abs(q.y - .5), .5) * (.45 + 1.1 * smoothstep(.0, .04, P.z)) * 1.5;
  #endif
  float nv = clamp(dot(n, o), .001, 1.); vec3 r = reflect(-o, n), f0 = mix(vec3(.04), albedo, metal);
  vec4 c = ro * vec4(-1., -.0275, -.572, .022) + vec4(1., .0425, 1.04, -.04); float a4 = min(c.x * c.x, exp2(-9.28 * nv)) * c.x + c.y; vec2 fr = vec2(-1.04, 1.04) * a4 + c.zw;
  float seen = clamp(dot(light, vec3(.4)) * 2.5 + .12, 0., 1.);
  vec3 shine = around(r, ro * 7.) * mix(1., seen, .85);
  #ifdef FLOOR
    vec2 m = Q.xy / Q.w + (n.xz - g.xz) * vec2(.05, .10); float lod = 1.2 + ro * 3.4; vec3 s = vec3(0.);
    for (int i = 0; i < 6; i++) { float an = float(i) * 2.4, rr = sqrt((float(i) + .5) / 6.) * exp2(lod) * .0011; s += min(textureLod(mirror, m + vec2(cos(an), sin(an) * 1.9) * rr, lod).rgb, vec3(6.)); }
    shine = s / 6. * 1.35;
  #else
    shine += television(r, ro) * tvOn * open * 1.6;
  #endif
  vec3 col = albedo * (1. - metal) * light + shine * (f0 * fr.x + fr.y);
  #ifdef FUZZ
    col += albedo * light * fuzz * pow(1. - nv, 3.);
  #endif
  #ifdef KEYS
    col += texture2D(keys, vec2(K, .5)).rgb;
  #endif
  #ifndef LIT
    col += glint;
  #endif
  col += emit;
  col *= expo;
  // The grading of a film: calmer ambers, softer highlights.
  float top = max(col.r, max(col.g, col.b)); col *= 1. / (1. + max(0., top - .4) * .8);
  col = mix(vec3(dot(col, vec3(.3, .55, .15))), col, mix(.93, .8, smoothstep(.3, 1.1, top))) * vec3(.99, .99, 1.03);
  gl_FragColor = vec4(col, 1.);
}`

interface SurfaceOptions {
  readonly map?: Texture | null
  readonly nmap?: Texture | null
  readonly rmap?: Texture | null
  /** The channel of [rmap] that holds the roughness. */
  readonly roughChannel?: 'r' | 'g'
  readonly tint?: ColorRepresentation | readonly [number, number, number]
  readonly rough?: number
  readonly metal?: number
  readonly bump?: number
  readonly rmul?: number
  /** The soft edge of a cloth. */
  readonly fuzz?: number
  /** The two light maps, or none for a light kept per vertex. */
  readonly lm0?: Texture | null
  readonly lm1?: Texture | null
  /** The brightest value of each light. */
  readonly s0?: number
  readonly s1?: number
  readonly side?: Side
}

/** What sets a surface apart: baked light, slats, floor, keyboard. */
export type SurfaceTrait = 'LIT' | 'LIGHT_MAP' | 'WALL' | 'FLOOR' | 'KEYS'

export function createSurface(
  light: RoomLight,
  options: SurfaceOptions,
  traits: readonly SurfaceTrait[] = [],
): ShaderMaterial {
  const { map = null, nmap = null, rmap = null, fuzz = 0, tint = '#fff' } = options
  const defines: Record<string, string> = { ROUGH: options.roughChannel ?? 'r' }
  for (const trait of traits) defines[trait] = ''
  if (map) defines.MAP = ''
  if (nmap) defines.NMAP = ''
  if (rmap) defines.RMAP = ''
  if (fuzz) defines.FUZZ = ''
  return new ShaderMaterial({
    vertexShader: vertex,
    fragmentShader: fragment,
    defines,
    side: options.side ?? FrontSide,
    uniforms: {
      ...light,
      map: { value: map },
      nmap: { value: nmap },
      rmap: { value: rmap },
      tint: { value: isTriplet(tint) ? new Color(...tint) : new Color(tint) },
      emit: { value: new Color(0) },
      rough: { value: options.rough ?? 0.5 },
      metal: { value: options.metal ?? 0 },
      bump: { value: options.bump ?? 1 },
      rmul: { value: options.rmul ?? 1 },
      fuzz: { value: fuzz },
      lm0: { value: options.lm0 ?? null },
      lm1: { value: options.lm1 ?? null },
      s0: { value: options.s0 ?? 1 },
      s1: { value: options.s1 ?? 1 },
    },
  })
}

const isTriplet = (
  tint: ColorRepresentation | readonly [number, number, number],
): tint is readonly [number, number, number] => Array.isArray(tint)
