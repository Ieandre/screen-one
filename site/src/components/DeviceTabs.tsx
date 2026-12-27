import { type KeyboardEvent, useRef } from 'react'
import { useI18n } from '../i18n/context'
import { type Device, devices, deviceTabId } from '../lib/devices'

interface DeviceTabsProps {
  readonly device: Device
  readonly onChange: (device: Device) => void
  /** The id of the title the tabs end: « Installez-le sur votre TV ». */
  readonly labelledBy: string
  readonly panelId: (device: Device) => string
  readonly className: string | undefined
  readonly tabClassName: string | undefined
}

/** The device to install the app on, chosen in the title itself. */
export function DeviceTabs({
  device,
  onChange,
  labelledBy,
  panelId,
  className,
  tabClassName,
}: DeviceTabsProps) {
  const { t } = useI18n()
  const tabs = useRef<Partial<Record<Device, HTMLButtonElement | null>>>({})

  const onKeyDown = (event: KeyboardEvent) => {
    if (event.key !== 'ArrowRight' && event.key !== 'ArrowLeft') return
    const step = event.key === 'ArrowRight' ? 1 : -1
    event.preventDefault()
    const next = devices.at((devices.indexOf(device) + step) % devices.length)
    if (!next) return
    onChange(next)
    tabs.current[next]?.focus()
  }

  return (
    <div role="tablist" aria-labelledby={labelledBy} className={className} onKeyDown={onKeyDown}>
      {devices.map((id) => (
        <button
          key={id}
          ref={(element) => {
            tabs.current[id] = element
          }}
          type="button"
          role="tab"
          id={deviceTabId(id)}
          aria-selected={device === id}
          aria-controls={panelId(id)}
          tabIndex={device === id ? 0 : -1}
          className={tabClassName}
          onClick={() => onChange(id)}
        >
          {t.install[id].name}
        </button>
      ))}
    </div>
  )
}
