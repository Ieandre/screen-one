import { type KeyboardEvent, type ReactNode, type RefObject, useEffect, useRef, useState } from 'react'
import { ButtonLink } from '../components/Button'
import { APK_URL, DOWNLOADER_CODE, MACOS_URL, WINDOWS_URL } from '../config'
import { useI18n } from '../i18n/context'
import type { Step } from '../i18n/types'
import { useReducedMotion, useSeenOnce } from '../lib/hooks'
import styles from './Install.module.css'

const devices = ['tv', 'pc', 'mac'] as const
type Device = (typeof devices)[number]

/** The pace of the remote: a pause, then one digit after the other. */
const pace = { start: 450, digit: 260 }

/**
 * How to install the app. The title ends with the device, which is chosen
 * there: what follows is for that one only.
 */
export function Install() {
  const { t } = useI18n()
  const sectionRef = useRef<HTMLElement>(null)
  const tabs = useRef<Partial<Record<Device, HTMLButtonElement | null>>>({})
  const seen = useSeenOnce(sectionRef, 0.15)
  const [device, setDevice] = useState<Device>('tv')

  const onKeyDown = (event: KeyboardEvent) => {
    if (event.key !== 'ArrowRight' && event.key !== 'ArrowLeft') return
    const step = event.key === 'ArrowRight' ? 1 : -1
    event.preventDefault()
    const next = devices.at((devices.indexOf(device) + step) % devices.length)
    if (!next) return
    setDevice(next)
    tabs.current[next]?.focus()
  }

  return (
    <section
      id="download"
      ref={sectionRef}
      className={`${styles.install} ${seen ? styles.seen : ''}`}
      aria-labelledby="install-title"
    >
      <h2 id="install-title" className={styles.title}>
        <span className={styles.titleInner}>{t.install.title}</span>
      </h2>
      <div
        role="tablist"
        aria-labelledby="install-title"
        className={styles.devices}
        onKeyDown={onKeyDown}
      >
        {devices.map((id) => (
          <button
            key={id}
            ref={(element) => {
              tabs.current[id] = element
            }}
            type="button"
            role="tab"
            id={`install-tab-${id}`}
            aria-selected={device === id}
            aria-controls="install-panel"
            tabIndex={device === id ? 0 : -1}
            className={styles.device}
            onClick={() => setDevice(id)}
          >
            {t.install[id].name}
          </button>
        ))}
      </div>

      <div
        key={device}
        role="tabpanel"
        id="install-panel"
        aria-labelledby={`install-tab-${device}`}
        className={styles.panel}
      >
        {device === 'tv' && <OnTv />}
        {device === 'pc' && <OnPc />}
        {device === 'mac' && <OnMac />}
      </div>
    </section>
  )
}

/** The code of Downloader, on a TV, and what to do with it. */
function OnTv() {
  const { t } = useI18n()
  const { typeCode, steps, requirements, preferFile, download } = t.install.tv
  const screenRef = useRef<HTMLDivElement>(null)
  const typed = useTypedCode(screenRef)
  return (
    <>
      <div className={styles.picture}>
        <div ref={screenRef} className={`${styles.screen} ${styles.tv}`}>
          <p className={styles.typeCode}>{typeCode}</p>
          <p className={styles.code}>
            <span className="visually-hidden">{DOWNLOADER_CODE ?? '—'}</span>
            <span aria-hidden="true">{typed}</span>
            <span className={styles.caret} aria-hidden="true" />
          </p>
        </div>
        <div className={styles.stand} />
      </div>
      <div className={styles.words}>
        <Steps steps={steps} />
        <p className={styles.file}>
          {requirements} {preferFile}{' '}
          <a className={styles.fileLink} href={APK_URL}>
            {download}
          </a>
        </p>
      </div>
    </>
  )
}

function OnPc() {
  const { t } = useI18n()
  const { download, requirements, steps, warning } = t.install.pc
  return (
    <>
      <Computer href={WINDOWS_URL} download={download} requirements={requirements} steps={steps} />
      <Warning title={warning.title}>
        <span className={styles.more}>{warning.more}</span>
        <span className={styles.answers}>
          <span className={styles.allow}>{warning.allow}</span>
          <span className={styles.refuse}>{warning.refuse}</span>
        </span>
      </Warning>
    </>
  )
}

function OnMac() {
  const { t } = useI18n()
  const { download, requirements, steps, warning } = t.install.mac
  return (
    <>
      <Computer href={MACOS_URL} download={download} requirements={requirements} steps={steps} />
      <Warning title={warning.title}>
        <span className={styles.blocked}>
          <span className={styles.blockedText}>{warning.text}</span>
          <span className={styles.allow}>{warning.allow}</span>
        </span>
      </Warning>
    </>
  )
}

function Computer({
  href,
  download,
  requirements,
  steps,
}: {
  href: string
  download: string
  requirements: string
  steps: readonly Step[]
}) {
  return (
    <div className={styles.words}>
      <ButtonLink href={href} icon="download">
        {download}
      </ButtonLink>
      <p className={styles.requirements}>{requirements}</p>
      <Steps steps={steps} />
    </div>
  )
}

/** What the system shows at the first opening, and where to press. The
    steps beside it say the same: screen readers skip it. */
function Warning({ title, children }: { title: string; children: ReactNode }) {
  return (
    <div className={styles.picture} aria-hidden="true">
      <div className={`${styles.screen} ${styles.warning}`}>
        <span className={styles.warningTitle}>{title}</span>
        {children}
      </div>
    </div>
  )
}

function Steps({ steps }: { steps: readonly Step[] }) {
  return (
    <ol className={styles.steps}>
      {steps.map((step) => (
        <li key={step.title} className={styles.step}>
          <span className={styles.stepTitle}>{step.title}</span>
          <span className={styles.stepText}>{step.text}</span>
        </li>
      ))}
    </ol>
  )
}

/** The code, typed digit after digit once [ref] is in view. */
function useTypedCode(ref: RefObject<Element | null>): string {
  const code = DOWNLOADER_CODE ?? '—'
  const reduced = useReducedMotion()
  const seen = useSeenOnce(ref, 0.55)
  const [length, setLength] = useState(0)

  useEffect(() => {
    if (!seen || reduced || length >= code.length) return
    const timer = window.setTimeout(
      () => setLength(length + 1),
      length === 0 ? pace.start : pace.digit,
    )
    return () => window.clearTimeout(timer)
  }, [seen, reduced, length, code])

  return reduced ? code : code.slice(0, length)
}
