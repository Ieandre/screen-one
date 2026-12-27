import { ReactLenis } from 'lenis/react'
import { useEffect } from 'react'
import { Footer } from './components/Footer'
import { Nav } from './components/Nav'
import { Hero } from './sections/Hero'
import { Install } from './sections/Install'
import { Screens } from './sections/Screens'
import { scrollOptions } from './setup'

/**
 * The home page without the living room, for those who asked for less motion
 * or whose device cannot draw it. [toDownload] opens it on the installation.
 */
export default function PlainPage({ toDownload }: { readonly toDownload: boolean }) {
  useEffect(() => {
    if (toDownload) document.getElementById('download')?.scrollIntoView()
    else window.scrollTo(0, 0)
  }, [toDownload])

  return (
    <>
      <ReactLenis root options={scrollOptions} />
      <Nav home />
      <main>
        <Hero />
        <Screens />
        <Install />
      </main>
      <Footer page="home" />
    </>
  )
}
