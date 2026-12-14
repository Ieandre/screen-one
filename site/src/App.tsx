import { ReactLenis } from 'lenis/react'
import { Footer } from './components/Footer'
import { Nav } from './components/Nav'
import { useI18n } from './i18n/context'
import { LanguageProvider } from './i18n/LanguageProvider'
import { Hero } from './sections/Hero'
import { Install } from './sections/Install'
import { Manifesto } from './sections/Manifesto'
import { Pairing } from './sections/Pairing'
import { Screens } from './sections/Screens'

/**
 * A weighted scroll; links to `#top` and `#download` glide there. Kept out
 * of the render: new options would make a new scroll.
 */
const scrollOptions = { autoRaf: true, lerp: 0.085, anchors: true } as const

export function App() {
  return (
    <LanguageProvider>
      <ReactLenis root options={scrollOptions} />
      <SkipLink />
      <Nav />
      <main>
        <Hero />
        <Manifesto />
        <Pairing />
        <Screens />
        <Install />
      </main>
      <Footer />
    </LanguageProvider>
  )
}

function SkipLink() {
  const { t } = useI18n()
  return (
    <a className="skip-link" href="#download">
      {t.skipToDownload}
    </a>
  )
}
