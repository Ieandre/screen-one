import { useMemo, useRef, useState } from 'react'
import logo from '../../../design/logo/02-logo/horizontal-fond-sombre-aplat.svg'
import still from '../../../docs/readme/source/banner-shot.webp'
import { useI18n } from '../i18n/context'
import { useReducedMotion, useSeenOnce } from '../lib/hooks'
import { easeBrand, lerp, segment } from '../lib/motion'
import { pinProgress, useScrollFrame } from '../lib/scroll'
import styles from './Pairing.module.css'
import { drawQr, fakeQrModules, fitCanvas } from './qr'

/**
 * A made-up subscription, as in the mockups of the app: a reserved domain
 * (`.example`), a local address and a code that lead nowhere.
 */
const demo = {
  server: 'http://tv.example:8080',
  username: 'camille',
  password: '••••••••••',
  receivedPassword: '•••••••••',
  address: '192.168.1.20:8080',
  code: '4821',
} as const

/** Where the phone is, as the TV says it. */
type Step = 'waiting' | 'connected' | 'received'

/** The moments of the scroll, from 0 to 1. */
const at = {
  draw: [0, 0.24],
  arrive: [0.1, 0.34],
  scan: [0.34, 0.45],
  connected: 0.46,
  typing: [
    [0.5, 0.6],
    [0.6, 0.66],
    [0.66, 0.72],
  ],
  press: [0.74, 0.79],
  received: 0.8,
  lines: 0.8,
} as const

/** The color of the modules: the dark of the selection, on the white plate. */
const qrColor = '#0b0b0e'

/**
 * Adding a subscription with the phone. The TV draws its QR code, the
 * phone comes up and scans it, the form is filled on the phone, and what it
 * sends lands on the TV, over the Wi-Fi, line after line.
 */
export function Pairing() {
  const { t } = useI18n()
  const { tv, phone } = t.pairing
  const reduced = useReducedMotion()
  const [step, setStep] = useState<Step>('waiting')
  const stepRef = useRef<Step>('waiting')

  const sectionRef = useRef<HTMLElement>(null)
  const headerRef = useRef<HTMLElement>(null)
  const tvQrRef = useRef<HTMLCanvasElement>(null)
  const phoneQrRef = useRef<HTMLCanvasElement>(null)
  const scansRef = useRef<(HTMLElement | null)[]>([])
  const phoneRef = useRef<HTMLDivElement>(null)
  const viewfinderRef = useRef<HTMLDivElement>(null)
  const typedRef = useRef<(HTMLElement | null)[]>([])
  const boxesRef = useRef<(HTMLElement | null)[]>([])
  const sendRef = useRef<HTMLSpanElement>(null)
  const valuesRef = useRef<(HTMLElement | null)[]>([])
  const dashesRef = useRef<(HTMLElement | null)[]>([])
  const drawnRef = useRef(-1)

  const seen = useSeenOnce(headerRef, 0.4)
  const modules = useMemo(() => fakeQrModules(), [])

  const typedValues = [demo.server, demo.username, demo.password]
  const fields = [
    { label: phone.server, received: demo.server },
    { label: phone.username, received: demo.username },
    { label: phone.password, received: demo.receivedPassword },
  ]

  useScrollFrame(() => {
    const section = sectionRef.current
    if (!section) return
    const p = reduced ? 1 : pinProgress(section)

    // The QR code draws itself, on the TV and in the phone's camera.
    const draw = segment(p, at.draw[0], at.draw[1])
    let resized = false
    for (const canvas of [tvQrRef.current, phoneQrRef.current]) {
      if (canvas && fitCanvas(canvas)) resized = true
    }
    if (resized || draw !== drawnRef.current) {
      drawnRef.current = draw
      for (const canvas of [tvQrRef.current, phoneQrRef.current]) {
        if (canvas) drawQr(canvas, modules, draw, qrColor)
      }
    }

    // The phone comes up in front of the TV.
    const phoneElement = phoneRef.current
    if (phoneElement) {
      const arrive = easeBrand(segment(p, at.arrive[0], at.arrive[1]))
      phoneElement.style.transform =
        `translate3d(0, ${(1 - arrive) * 70}%, 0) rotate(${lerp(-11, -4, arrive)}deg)`
      phoneElement.style.opacity = String(segment(p, at.arrive[0], at.arrive[0] + 0.08))
    }

    // A line of light reads the code.
    const scan = segment(p, at.scan[0], at.scan[1])
    for (const line of scansRef.current) {
      if (!line) continue
      line.style.transform = `translate3d(0, ${scan * 100}%, 0)`
      line.style.opacity = String(Math.sin(Math.PI * scan))
    }
    // The corners of the viewfinder turn champagne once the code is read.
    const viewfinder = viewfinderRef.current
    const read = String(scan >= 0.9)
    if (viewfinder && viewfinder.dataset.read !== read) viewfinder.dataset.read = read

    const next: Step = p >= at.received ? 'received' : p >= at.connected ? 'connected' : 'waiting'
    if (next !== stepRef.current) {
      stepRef.current = next
      setStep(next)
    }

    // The form fills, field after field.
    at.typing.forEach(([start, end], i) => {
      const typed = typedRef.current[i]
      const value = typedValues[i] ?? ''
      const share = segment(p, start, end)
      const text = value.slice(0, Math.round(share * value.length))
      if (typed && typed.textContent !== text) typed.textContent = text
      const box = boxesRef.current[i]
      const typing = String(share > 0 && share < 1)
      if (box && box.dataset.typing !== typing) box.dataset.typing = typing
    })
    if (sendRef.current && styles.pressed) {
      sendRef.current.classList.toggle(styles.pressed, p >= at.press[0] && p < at.press[1])
    }

    // What the phone sent lands on the TV, line after line.
    fields.forEach((_, i) => {
      const shown = easeBrand(segment(p, at.lines + i * 0.035, at.lines + 0.06 + i * 0.035))
      const value = valuesRef.current[i]
      if (value) {
        value.style.opacity = String(shown)
        value.style.transform = `translate3d(0, ${(1 - shown) * 0.55}em, 0)`
      }
      const dash = dashesRef.current[i]
      if (dash) dash.style.opacity = String(1 - shown)
    })
  })

  // Each list of elements the scroll drives, filled by its ref callbacks.
  const scanAt = (i: number) => (element: HTMLElement | null) => {
    scansRef.current[i] = element
  }
  const typedAt = (i: number) => (element: HTMLElement | null) => {
    typedRef.current[i] = element
  }
  const boxAt = (i: number) => (element: HTMLElement | null) => {
    boxesRef.current[i] = element
  }
  const valueAt = (i: number) => (element: HTMLElement | null) => {
    valuesRef.current[i] = element
  }
  const dashAt = (i: number) => (element: HTMLElement | null) => {
    dashesRef.current[i] = element
  }

  const status = step === 'received' ? tv.received : step === 'connected' ? tv.connected : tv.waiting
  const phoneScreen = step === 'received' ? 'sent' : step === 'connected' ? 'form' : 'camera'

  return (
    <section
      ref={sectionRef}
      className={`${styles.pairing} ${reduced ? styles.reduced : ''}`}
      aria-labelledby="pairing-title"
    >
      <div className={styles.stage}>
        <header ref={headerRef} className={`${styles.header} ${seen ? styles.seen : ''}`}>
          <h2 id="pairing-title" className={styles.title}>
            {t.pairing.title.map((line) => (
              <span key={line} className={styles.titleLine}>
                <span className={styles.titleInner}>{line}</span>
              </span>
            ))}
          </h2>
          <p className={styles.body}>{t.pairing.body}</p>
        </header>

        <div className={styles.devices} aria-hidden="true">
          {/* The TV, on « Ajoutez votre abonnement ». */}
          <div className={styles.tv}>
            <div className={styles.tvScreen} data-step={step}>
              <img className={styles.tvPicture} src={still} alt="" />
              <div className={styles.tvContent}>
                <p className={styles.tvTitle}>{tv.title}</p>
                <p className={styles.tvLead}>{tv.lead}</p>
                <div className={styles.tvRow}>
                  <div className={styles.plate}>
                    <canvas ref={tvQrRef} className={styles.qr} />
                    <span ref={scanAt(0)} className={styles.scan} />
                  </div>

                  <div className={styles.phoneColumn}>
                    <p className={styles.status}>
                      <span className={styles.dot} />
                      <span key={status} className={styles.statusText}>
                        {status}
                      </span>
                    </p>
                    <p className={styles.open}>
                      {tv.open} <span className={styles.address}>{demo.address}</span>{' '}
                      {tv.typeCode}
                    </p>
                    <p className={styles.code}>{demo.code}</p>
                  </div>

                  <div className={styles.received}>
                    <p className={styles.receivedTitle}>{tv.receivedTitle}</p>
                    {fields.map((field, i) => (
                      <div key={field.label} className={styles.receivedLine}>
                        <span className={styles.receivedLabel}>{field.label}</span>
                        <span className={styles.receivedSlot}>
                          <span ref={dashAt(i)} className={styles.dash}>
                            —
                          </span>
                          <span ref={valueAt(i)} className={styles.receivedValue}>
                            {field.received}
                          </span>
                        </span>
                      </div>
                    ))}
                    <p className={styles.privacy}>
                      <Padlock />
                      {tv.privacy}
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* The phone, and the page the TV serves it. */}
          <div className={styles.phoneSlot}>
            <div ref={phoneRef} className={styles.phone}>
              <div className={styles.phoneScreen} data-screen={phoneScreen}>
                <span className={styles.island} />

                <div className={`${styles.layer} ${styles.camera}`}>
                  <div ref={viewfinderRef} className={styles.viewfinder}>
                    <span className={styles.corners} />
                    <div className={styles.cameraPlate}>
                      <canvas ref={phoneQrRef} className={styles.qr} />
                      <span ref={scanAt(1)} className={styles.scan} />
                    </div>
                  </div>
                </div>

                <div className={`${styles.layer} ${styles.page}`}>
                  <img className={styles.phoneLogo} src={logo} alt="" />
                  <p className={styles.phoneTitle}>{phone.title}</p>
                  <p className={styles.phoneLead}>{phone.forTv}</p>
                  <div className={styles.tabs}>
                    <span className={styles.tabOn}>{phone.credentials}</span>
                    <span className={styles.tab}>{phone.link}</span>
                  </div>
                  <div className={styles.fields}>
                    {[phone.server, phone.username, phone.password].map((label, i) => (
                      <div key={label} className={styles.field}>
                        <span className={styles.fieldLabel}>{label}</span>
                        <span ref={boxAt(i)} className={styles.box}>
                          <span ref={typedAt(i)} className={styles.typed} />
                          <span className={styles.caret} />
                        </span>
                      </div>
                    ))}
                  </div>
                  <span ref={sendRef} className={styles.send}>
                    {phone.send}
                  </span>
                  <p className={styles.note}>
                    <Padlock />
                    {phone.localOnly}
                  </p>
                </div>

                <div className={`${styles.layer} ${styles.page} ${styles.sent}`}>
                  <img className={styles.phoneLogo} src={logo} alt="" />
                  <p className={styles.sentTitle}>
                    <Check />
                    {phone.sent}
                  </p>
                  <p className={styles.sentLead}>{phone.next}</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  )
}

function Padlock() {
  return (
    <svg
      className={styles.padlock}
      viewBox="0 0 16 16"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.5"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <rect x="3" y="7" width="10" height="7.5" rx="1.8" />
      <path d="M5.5 7V5a2.5 2.5 0 0 1 5 0v2" />
    </svg>
  )
}

function Check() {
  return (
    <svg
      className={styles.check}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2.6"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <path d="m4.5 12.5 5 5 10-11" />
    </svg>
  )
}
