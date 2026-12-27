import { type Material, type Object3D, Mesh, Points, ShaderMaterial, Texture } from 'three'

/** Frees what [root] and everything under it keep on the graphics card. */
export function disposeTree(root: Object3D): void {
  root.traverse((node) => {
    if (!(node instanceof Mesh || node instanceof Points)) return
    node.geometry.dispose()
    const materials: Material[] = Array.isArray(node.material) ? node.material : [node.material]
    materials.forEach(disposeMaterial)
  })
}

function disposeMaterial(material: Material): void {
  const values: unknown[] = Object.values(material)
  if (material instanceof ShaderMaterial) {
    values.push(...Object.values(material.uniforms).map((uniform) => uniform.value as unknown))
  }
  for (const value of values) if (value instanceof Texture) value.dispose()
  material.dispose()
}
