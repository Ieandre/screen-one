import { ReactLenis } from 'lenis/react'
import { Footer } from '../components/Footer'
import { Nav } from '../components/Nav'
import { LanguageProvider } from '../i18n/LanguageProvider'
import type { Dictionary } from '../i18n/types'
import { scrollOptions } from '../setup'
import { PrivacyPolicy } from './PrivacyPolicy'

const privacyMeta = (t: Dictionary) => t.privacy.meta

/** The page `privacy/`: the privacy policy, in French and in English. */
export function PrivacyApp() {
  return (
    <LanguageProvider meta={privacyMeta}>
      <ReactLenis root options={scrollOptions} />
      <Nav />
      <main>
        <PrivacyPolicy />
      </main>
      <Footer page="privacy" />
    </LanguageProvider>
  )
}
