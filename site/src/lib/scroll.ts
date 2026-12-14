import { useLenis } from 'lenis/react'
import { useEffectEvent, useLayoutEffect } from 'react'
import { clamp } from './motion'

/**
 * Calls [onFrame] once at first, then on every frame of scrolling and on
 * every resize. The sections draw their scroll-driven motion in it, by
 * writing transforms and opacities straight to their elements: React does
 * not render again while the page scrolls.
 */
export function useScrollFrame(onFrame: () => void): void {
  const lenis = useLenis()
  const frame = useEffectEvent(onFrame)

  useLayoutEffect(() => {
    const run = () => frame()
    run()
    window.addEventListener('resize', run)
    let stop: () => void
    if (lenis) {
      stop = lenis.on('scroll', run)
    } else {
      window.addEventListener('scroll', run, { passive: true })
      stop = () => window.removeEventListener('scroll', run)
    }
    return () => {
      window.removeEventListener('resize', run)
      stop()
    }
  }, [lenis])
}

/**
 * How far the page has scrolled through a section whose stage is pinned:
 * 0 when its top reaches the top of the screen, 1 when its bottom reaches
 * the bottom of the screen.
 */
export function pinProgress(section: HTMLElement): number {
  const rect = section.getBoundingClientRect()
  const range = rect.height - window.innerHeight
  if (range <= 0) return rect.top < 0 ? 1 : 0
  return clamp(-rect.top / range)
}

/** The scroll position at which a pinned section reaches [progress]. */
export function pinScrollTop(section: HTMLElement, progress: number): number {
  const rect = section.getBoundingClientRect()
  const top = rect.top + window.scrollY
  return top + (rect.height - window.innerHeight) * progress
}

/** The position of [element] inside [ancestor], transforms left out. */
export function offsetWithin(element: HTMLElement, ancestor: HTMLElement) {
  let x = 0
  let y = 0
  let node: HTMLElement | null = element
  while (node && node !== ancestor) {
    x += node.offsetLeft
    y += node.offsetTop
    node = node.offsetParent as HTMLElement | null
  }
  return { x, y }
}
