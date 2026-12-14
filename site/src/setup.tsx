import '@fontsource-variable/inter'
import '@fontsource-variable/inter-tight'
import '@fontsource-variable/jetbrains-mono'
import 'lenis/dist/lenis.css'
import './styles/global.css'
import { type ReactNode, StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

/** Shows [page] in `#root`, with the fonts and the styles every page shares. */
export function mount(page: ReactNode): void {
  const root = document.getElementById('root')
  if (!root) throw new Error('The page has no #root element')
  createRoot(root).render(<StrictMode>{page}</StrictMode>)
}

/**
 * A weighted scroll; links to `#top` and `#download` glide there. Kept out
 * of the render: new options would make a new scroll.
 */
export const scrollOptions = { autoRaf: true, lerp: 0.085, anchors: true } as const
