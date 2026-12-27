/** The screens of the app shown in the living room. */
export type ScreenName = 'home' | 'title' | 'series' | 'search' | 'grid' | 'player' | 'films'

/**
 * The moments of the visit, in screen heights scrolled. Everything in the
 * living room follows the scroll through them.
 */
export const at = {
  /** The house goes dark. */
  dark: 0.3,
  /** The wall of images stands around the visitor. */
  wall: 0.72,
  /** The wall goes back into the TV. */
  gather: 1.2,
  /** Only the TV is left, beside the promise. */
  one: 1.92,
  leave: 2.7,
  /** The whole room, from the back. */
  wide: 3.7,
  /** The remote, in hand. */
  table: 4.95,
  couch: 6.1,
  /** The computer. */
  desk: 7.1,
  /** The computer fills the view, then we go through it. */
  dive: 8.75,
  through: 9.1,
  /** The film, at the end of the tunnel. */
  film: 10.75,
  back: 11.05,
  install: 12.05,
  end: 12.55,
} as const

/** The height of the whole visit, in screen heights: its last view stays. */
export const visitHeight = at.end + 1

export type Place = 'tv' | 'pc'

interface Stop {
  readonly screen: ScreenName
  readonly at: number
  readonly place: Place
  /**
   * Its caption, among `screens.items` of the dictionaries, or the film left
   * on the TV that the computer goes on with.
   */
  readonly item: number | 'follows'
}

/** The screens the visitor stops at: on the TV, then on the computer. */
export const stops: readonly Stop[] = [
  { screen: 'home', at: 4.95, place: 'tv', item: 0 },
  { screen: 'title', at: 5.3, place: 'tv', item: 1 },
  { screen: 'series', at: 5.65, place: 'tv', item: 2 },
  { screen: 'player', at: 6, place: 'tv', item: 5 },
  { screen: 'player', at: 7.15, place: 'pc', item: 'follows' },
  { screen: 'search', at: 7.7, place: 'pc', item: 4 },
  { screen: 'grid', at: 8.15, place: 'pc', item: 3 },
]

/** The stop nearest to [u]. */
export function stopAt(u: number): number {
  let nearest = 0
  stops.forEach((stop, index) => {
    if (Math.abs(stop.at - u) < Math.abs((stops[nearest]?.at ?? 0) - u)) nearest = index
  })
  return nearest
}

/** The light each screen throws into the room. */
export const screenTints: Readonly<Record<ScreenName | 'code', string>> = {
  home: '#7da4d8',
  title: '#a8a067',
  series: '#3aa9bd',
  search: '#c0696b',
  grid: '#b392a4',
  player: '#e0603a',
  films: '#7da4d8',
  code: '#dcb673',
}
