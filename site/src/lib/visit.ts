/** What Chrome tells about the device and the connection. */
interface NavigatorHints {
  readonly connection?: { readonly saveData?: boolean }
  /** In GB, rounded. */
  readonly deviceMemory?: number
}

/**
 * Whether this browser can show the living room, and should: a visitor who
 * saves their data, or a device short of memory, gets the page without it.
 */
export function canVisit(): boolean {
  const { connection, deviceMemory = 8 } = navigator as NavigatorHints
  return (
    'WebGL2RenderingContext' in window &&
    'DecompressionStream' in window &&
    'createImageBitmap' in window &&
    !connection?.saveData &&
    deviceMemory >= 2
  )
}
