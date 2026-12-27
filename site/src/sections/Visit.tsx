import { useEffect, useEffectEvent, useRef, useState } from 'react'
import { ButtonLink } from '../components/Button'
import { DeviceTabs } from '../components/DeviceTabs'
import { Footer } from '../components/Footer'
import { Nav } from '../components/Nav'
import { APK_URL, DOWNLOADER_CODE, MACOS_URL, REPOSITORY_URL, WINDOWS_URL } from '../config'
import { useI18n } from '../i18n/context'
import type { Step } from '../i18n/types'
import { type Device, devices, deviceTabId } from '../lib/devices'
import { loadAssets } from '../scene/assets'
import type { LivingRoom, Stage } from '../scene/livingRoom'
import { at, stops, visitHeight } from '../scene/timeline'
import styles from './Visit.module.css'

/** The longest the visitor waits for the living room, in milliseconds. */
const longestWait = 15_000
/** How far the line of light goes with the download: the rest is the room being set up. */
const downloadShare = 0.85
/** The curtain that hides a jump: see `.curtain`. */
const curtainDuration = 280

const code = DOWNLOADER_CODE ?? '—'
const panelId = (device: Device) => `install-panel-${device}`

/** The parts of the page that the scene moves, by name. */
type Parts = { -readonly [Name in Exclude<keyof Stage, 'headline' | 'details'>]?: Stage[Name] }

/**
 * The home page: an evening in a living room. The scroll takes the visitor
 * from the couch to the remote, to the computer, through its screen, and to
 * the installation. The scene is drawn by [LivingRoom], under the words.
 *
 * [onLeave] gives up on it for the plain page, open on the download or not.
 */
export function Visit({ onLeave }: { readonly onLeave: (toDownload: boolean) => void }) {
  const { t } = useI18n()
  const [ready, setReady] = useState(false)
  const [stop, setStop] = useState(0)
  const [device, setDevice] = useState<Device>('tv')
  const [closed, setClosed] = useState(false)

  const parts = useRef<Parts>({})
  const headline = useRef<(HTMLElement | null)[]>([])
  const details = useRef<(HTMLElement | null)[]>([])
  const ray = useRef<HTMLDivElement>(null)
  const room = useRef<LivingRoom>(null)

  const leave = useEffectEvent(onLeave)
  const openOptions = useEffectEvent(() => ({
    install: t.install,
    device,
    downloaderCode: code,
    onStop: setStop,
    onLost: () => leave(false),
  }))

  useEffect(() => {
    const abort = new AbortController()
    const { signal } = abort
    const giveUp = (reason: unknown) => {
      if (signal.aborted) return
      console.warn('The living room cannot be shown', reason)
      abort.abort()
      leave(window.location.hash === '#download')
    }
    const timeout = window.setTimeout(() => giveUp('it took too long'), longestWait)

    if (window.location.hash === '#download') scrollToMoment(at.install + 0.3)
    const assets = loadAssets(signal, (done) => {
      ray.current?.style.setProperty('--loaded', String(done < 1 ? done * downloadShare : 1))
      if (done === 1) ray.current?.style.setProperty('--pace', '1100ms var(--curve)')
    })
    import('../scene/livingRoom')
      .then(({ LivingRoom }) => {
        signal.throwIfAborted()
        const stage = toStage(parts.current, headline.current, details.current)
        return LivingRoom.open(stage, assets, { ...openOptions(), signal })
      })
      .then((opened) => {
        room.current = opened
        setReady(true)
      })
      .catch(giveUp)
      .finally(() => window.clearTimeout(timeout))

    return () => {
      window.clearTimeout(timeout)
      abort.abort()
      room.current?.dispose()
      room.current = null
    }
  }, [])

  useEffect(() => room.current?.setLanguage(t.install), [t])
  useEffect(() => room.current?.setDevice(device), [device])

  const focusInstall = () => parts.current.install?.focus({ preventScroll: true })

  // Links inside the page jump behind a curtain, instead of rushing through
  // the whole visit.
  const jump = useEffectEvent((download: boolean) => {
    if (!room.current) {
      if (download) onLeave(true)
      return
    }
    setClosed(true)
    window.setTimeout(() => {
      scrollToMoment(download ? at.install + 0.3 : 0)
      room.current?.land()
      setClosed(false)
      if (download) requestAnimationFrame(() => requestAnimationFrame(focusInstall))
    }, curtainDuration)
  })

  useEffect(() => {
    const onClick = (event: MouseEvent) => {
      if (event.defaultPrevented || event.metaKey || event.ctrlKey || event.shiftKey) return
      const link = event.target instanceof Element && event.target.closest('a')
      const target = link && link.getAttribute('href')
      if (target !== '#download' && target !== '#top') return
      event.preventDefault()
      jump(target === '#download')
    }
    document.addEventListener('click', onClick)
    return () => document.removeEventListener('click', onClick)
  }, [])

  const part =
    <Name extends keyof Parts>(name: Name) =>
    (element: Parts[Name] | null) => {
      parts.current[name] = element ?? undefined
    }
  const say = (index: number) => (element: HTMLElement | null) => {
    headline.current[index] = element
  }
  const detail = (index: number) => (element: HTMLElement | null) => {
    details.current[index] = element
  }

  const [promise, answer] = t.hero.headline
  const lastSpace = promise.lastIndexOf(' ')
  const shown = stops[stop]
  const { follows } = t.screens
  const caption = shown && (shown.item === 'follows' ? follows : t.screens.items[shown.item])
  const place = shown?.item === 'follows' ? follows.place : t.screens.places[shown?.place ?? 'tv']

  return (
    <div className={styles.page}>
      <Nav home still />
      <main ref={part('visit')} style={{ height: `${visitHeight * 100}svh` }}>
        <div ref={part('stage')} className={styles.stage}>
          <canvas ref={part('canvas')} className={styles.canvas} aria-hidden="true" />
          <div ref={part('shade')} className={styles.shade} />
          <div ref={ray} className={`${styles.ray} ${ready ? styles.gone : ''}`} />

          <h1 className="visually-hidden">Screen One</h1>
          <p ref={part('tagline')} className={styles.tagline}>
            {t.hero.tagline}
          </p>

          <div ref={part('veil')} className={styles.veil} />
          <div ref={part('promise')} className={styles.promise}>
            <h2 className={styles.headline}>
              <span ref={say(0)}>{promise.slice(0, lastSpace)}</span>{' '}
              <span ref={say(1)}>{promise.slice(lastSpace + 1)}</span>{' '}
              <span ref={say(2)}>{answer}</span>
            </h2>
            <p ref={detail(0)} className={styles.body}>
              {t.hero.body}
            </p>
            <div ref={detail(1)} className={styles.actions}>
              <ButtonLink href="#download">{t.hero.download}</ButtonLink>
              <ButtonLink href={REPOSITORY_URL} variant="glass" external>
                {t.hero.source}
              </ButtonLink>
            </div>
            <p ref={detail(2)} className={styles.body}>
              {t.hero.tvCode} <b className={styles.code}>{code}</b>
            </p>
          </div>

          <section className="visually-hidden">
            <h2>{t.screens.title.join(' ')}</h2>
            <ul>
              {t.screens.items.map((item) => (
                <li key={item.title}>
                  {item.title}. {item.text}
                </li>
              ))}
              <li>
                {follows.title}. {follows.text}
              </li>
            </ul>
          </section>
          <p ref={part('place')} className={styles.place} aria-hidden="true">
            {place.map((line) => (
              <span key={line}>{line}</span>
            ))}
          </p>
          <div ref={part('caption')} className={styles.caption} aria-hidden="true">
            {caption && (
              <div key={caption.title} className={styles.captionWords}>
                <p className={styles.captionTitle}>{caption.title}</p>
                <p>{caption.text}</p>
              </div>
            )}
          </div>

          <div ref={part('side')} className={styles.side} />
          <section
            ref={part('install')}
            className={styles.install}
            aria-labelledby="visit-install-title"
            tabIndex={-1}
          >
            <h2 id="visit-install-title" className={styles.installTitle}>
              {t.install.title}
            </h2>
            <DeviceTabs
              device={device}
              onChange={setDevice}
              labelledBy="visit-install-title"
              panelId={panelId}
              className={styles.devices}
              tabClassName={styles.device}
            />
            <div className={styles.panels}>
              {devices.map((id) => (
                <div
                  key={id}
                  role="tabpanel"
                  id={panelId(id)}
                  aria-labelledby={deviceTabId(id)}
                  className={`${styles.panel} ${id === device ? styles.chosen : ''}`}
                >
                  <InstallOn device={id} />
                </div>
              ))}
            </div>
          </section>
          <div className={`${styles.curtain} ${closed ? styles.closed : ''}`} />
        </div>
      </main>
      <Footer page="home" />
    </div>
  )
}

function InstallOn({ device }: { readonly device: Device }) {
  const { t } = useI18n()
  if (device === 'tv') {
    const { steps, requirements, preferFile, download } = t.install.tv
    return (
      <>
        <Steps steps={steps} />
        <p>
          {requirements} {preferFile}{' '}
          <a className={styles.file} href={APK_URL}>
            {download}
          </a>
        </p>
      </>
    )
  }
  const { download, requirements, steps } = t.install[device]
  return (
    <>
      <div className={styles.button}>
        <ButtonLink href={device === 'pc' ? WINDOWS_URL : MACOS_URL} icon="download">
          {download}
        </ButtonLink>
        <p className={styles.requirements}>{requirements}</p>
      </div>
      <Steps steps={steps} />
    </>
  )
}

function Steps({ steps }: { readonly steps: readonly Step[] }) {
  return (
    <ol className={styles.steps}>
      {steps.map((step) => (
        <li key={step.title}>
          <span className={styles.stepTitle}>
            {step.title}
            {step.code && ` ${code}`}
          </span>
          {step.text}
        </li>
      ))}
    </ol>
  )
}

const scrollToMoment = (moment: number) => {
  const visit = document.querySelector('main')
  const height = visit ? visit.offsetHeight / visitHeight : window.innerHeight
  window.scrollTo({ top: moment * height, behavior: 'instant' })
}

function toStage(
  parts: Parts,
  [first, second, answer]: readonly (HTMLElement | null)[],
  details: readonly (HTMLElement | null)[],
): Stage {
  const { visit, stage, canvas, tagline, veil, side, shade, promise, place, caption, install } =
    parts
  if (
    !visit || !stage || !canvas || !tagline || !veil || !side || !shade || !promise || !place ||
    !caption || !install || !first || !second || !answer
  ) {
    throw new Error('A part of the living room is missing from the page')
  }
  return {
    visit,
    stage,
    canvas,
    tagline,
    veil,
    side,
    shade,
    promise,
    place,
    caption,
    install,
    headline: [first, second, answer],
    details: details.filter((detail) => detail !== null),
  }
}
