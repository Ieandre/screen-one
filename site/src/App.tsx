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
import { scrollOptions } from './setup'

export function App() {
  return (
    <LanguageProvider>
      <ReactLenis root options={scrollOptions} />
      <SkipLink />
      <Nav home />
      <main>
        <Hero />
        <Manifesto />
        <Pairing />
        <Screens />
        <Install />
      </main>
      <Footer home />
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
