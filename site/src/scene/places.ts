/** The TV on the wall, in meters. */
export const tvPlace = { width: 2.4, height: 1.35, y: 1.42, z: 0.14 } as const

/** The screens of the two desks, in meters. */
export const pcScreen = { width: 0.75, height: 0.422 } as const
export const macScreen = { width: 0.476, height: 0.298 } as const

/**
 * What the floor does not mirror and nothing reflects: the keyboard, the
 * remote. They are too small to be missed, and drawn once instead of twice.
 */
export const detailLayer = 1
