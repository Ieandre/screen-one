import type { Device } from '../lib/devices'
import { clamp } from '../lib/motion'
import { type Pose, pose, type View, view } from './path'
import { macScreen, pcScreen, tvPlace } from './places'
import { at } from './timeline'

/** Where the film waits, at the end of the tunnel. */
const tunnelEnd = -34

/** Every place the camera goes, for one shape of screen. */
export interface Route {
  /** In the room, until the computer fills the view. */
  readonly visit: readonly Pose[]
  /** Through the screen, down the tunnel of posters, up to the film. */
  readonly tunnel: readonly Pose[]
  /** The TV filling the view, on the way back into the room. */
  readonly tv: View
  /** In front of each device, for its installation. */
  readonly devices: Readonly<Record<Device, View>>
}

export function createRoute(aspect: number, portrait: boolean): Route {
  /** One value for a wide screen, the other for a narrow one. */
  const or = <T>(wide: T, narrow: T): T => (portrait ? narrow : wide)
  const { width, height, y, z } = tvPlace

  const fov = or(36, 50)
  // A little closer than the edge: a frame never shows around the picture.
  const fill = (w: number, h: number) =>
    Math.min(h / spread(fov), w / (spread(fov) * aspect)) * 0.985
  const tvFull = (depth: number) => view([0, y, depth + fill(width, height)], [0, y, depth], fov)
  const pcNear = fill(pcScreen.width, pcScreen.height)

  const share = or(0.45, 0.8)
  const deviceFov = 38
  const distance = (w: number) => w / share / (spread(deviceFov) * aspect)
  const side = or(0.2, 0)
  const up = or(0, 0.27)

  return {
    visit: [
      pose(0, or(view([0.6, 1.66, 8.5], [-0.32, 1.5, 0], 41), view([0.35, 1.7, 9.5], [0, 1.6, 0], 64)), true),
      pose(at.wall - 0.02, or(view([0, y, 4.7], [0, y, 0], 50), view([0, y, 4.75], [0, y, 0], 62))),
      pose(at.gather, view([0, y, 4.5], [0, y, 0], or(50, 62))),
      // On a phone, the view goes down to the words once the wall has left.
      ...or([], [pose(at.gather + 0.36, view([0, y, 4.6], [0, y, 0], 61))]),
      pose(
        at.one,
        or(view([-0.62, 0.94, 4.95], [0, 1.13, 0], 35, 0.2), view([0, 1.36, 5.75], [0, 1.36, 0], 54, 0, 0.2)),
        true,
      ),
      pose(
        at.leave,
        or(view([-0.48, 0.96, 4.75], [0, 1.14, 0], 35, 0.2), view([0, 1.36, 5.55], [0, 1.36, 0], 54, 0, 0.2)),
        true,
      ),
      pose(at.wide, view(or([2.5, 1.95, 9.3], [1.3, 1.9, 9.9]), [-0.1, 1, 0], or(50, 62))),
      pose(at.table - 0.55, view(or([1.5, 1.35, 6.3], [0.9, 1.5, 7]), [0, 0.85, 1.4], or(52, 62))),
      pose(
        at.table,
        or(view([0.34, 0.98, 4.3], [0.02, 0.92, 2.2], 50, 0.13), view([0.2, 1.08, 5], [0.03, 0.86, 2.4], 60)),
        true,
      ),
      pose(
        at.couch,
        or(view([0.2, 0.97, 4.24], [0.02, 0.93, 2.2], 50, 0.13), view([0, 1.06, 4.9], [0.03, 0.88, 2.4], 60)),
      ),
      pose(
        at.desk,
        or(
          view([-2.32, 1.45, 3.42], [-3.92, 1.04, 3.2], 44, 0.17),
          view([-2.05, 1.5, 3.28], [-3.92, 1.08, 3.2], 60),
        ),
        true,
      ),
      pose(
        at.dive - 0.45,
        or(
          view([-2.4, 1.42, 3.34], [-3.92, 1.06, 3.2], 44, 0.17),
          view([-2.12, 1.47, 3.24], [-3.92, 1.09, 3.2], 60),
        ),
      ),
      pose(at.dive, view([-3.923 + pcNear, 1.17, 3.2], [-3.923, 1.17, 3.2], fov), true),
    ],
    // The cut cannot be seen: the computer, then the TV, fill the view with
    // the same picture.
    tunnel: [
      pose(at.dive, tvFull(z), true),
      pose(at.through, view([0, y, 0], [0, y, -4], fov + 14)),
      pose(at.through + 0.5, view([0.55, y + 0.35, -9], [-0.2, y - 0.1, -14], fov + 26)),
      pose(at.through + 1.1, view([-0.5, y - 0.3, -20.5], [0.2, y + 0.1, -26], fov + 22)),
      pose(at.film, tvFull(tunnelEnd), true),
    ],
    tv: tvFull(z),
    devices: {
      tv: view([or(-0.75, 0.3), 1.38, z + distance(width)], [0, 1.36, 0], deviceFov, side, up),
      pc: view(
        [-3.94 + distance(pcScreen.width), 1.28, 3.2 + or(0.28, 0)],
        [-3.94, 1.13, 3.2],
        deviceFov,
        side,
        up,
      ),
      mac: view(
        [3.99 - distance(macScreen.width), 1.15, 3.4 - or(0.14, 0)],
        [3.99, 0.97, 3.4],
        deviceFov,
        side,
        up,
      ),
    },
  }
}

/** The height seen at a distance of 1, for a field of view in degrees. */
const spread = (fov: number): number => Math.tan((clamp(fov, 1, 179) * Math.PI) / 360) * 2
