/** What the app installs on. */
export const devices = ['tv', 'pc', 'mac'] as const
export type Device = (typeof devices)[number]

/** The id of the tab that chooses [device]. */
export const deviceTabId = (device: Device) => `install-tab-${device}`
