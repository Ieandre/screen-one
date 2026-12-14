import { useEffect } from 'react'

/** The longest the room stays dark, if a font or the first picture is slow. */
const longestWait = 1800

/**
 * The room is dark until the fonts and the first picture are ready, so the
 * opening never shows a font swapping or a picture loading. Then `<html>`
 * gets `data-ready`, and every opening animation starts from it.
 */
export function useLightsOn(firstPicture: string): void {
  useEffect(() => {
    let done = false
    const lightsOn = () => {
      if (done) return
      done = true
      document.documentElement.dataset.ready = ''
    }

    const picture = new Image()
    picture.src = firstPicture
    const timeout = window.setTimeout(lightsOn, longestWait)

    Promise.all([document.fonts.ready, picture.decode()])
      .catch((error: unknown) => {
        // The opening still plays: a picture that cannot be decoded shows
        // the dark screen behind it.
        console.warn('The first picture of the page could not be decoded', error)
      })
      .finally(lightsOn)

    return () => window.clearTimeout(timeout)
  }, [firstPicture])
}
