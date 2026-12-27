import { lazy, Suspense, useCallback, useState } from 'react'
import { useI18n } from './i18n/context'
import { LanguageProvider } from './i18n/LanguageProvider'
import { useReducedMotion } from './lib/hooks'
import { canVisit } from './lib/visit'
import { Visit } from './sections/Visit'

const PlainPage = lazy(() => import('./PlainPage'))

const asksForDownload = () => window.location.hash === '#download'

export function App() {
  return (
    <LanguageProvider>
      <SkipLink />
      <Home />
    </LanguageProvider>
  )
}

/** The living room, or the page without it when it cannot be shown. */
function Home() {
  const reduced = useReducedMotion()
  const [plain, setPlain] = useState(() => !canVisit())
  const [toDownload, setToDownload] = useState(asksForDownload)
  const leave = useCallback((download: boolean) => {
    setToDownload(download)
    setPlain(true)
  }, [])

  if (!reduced && !plain) return <Visit onLeave={leave} />
  return (
    <Suspense fallback={null}>
      <PlainPage toDownload={toDownload} />
    </Suspense>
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
