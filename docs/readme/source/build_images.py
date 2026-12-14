"""Builds the pictures of the README from their sources.

Usage, from the repository root (Python 3.10+ with Pillow, Google Chrome, and
FFmpeg for the motion preview):

    python docs/readme/source/build_images.py [CAPTURES_DIR]

CAPTURES_DIR, when given, holds what was captured on the device:

- `<name>.png`: a screen capture, 1920 x 1080, as `adb exec-out screencap -p`
  writes it. It becomes docs/readme/screenshots/<name>.webp, with rounded
  corners. The one named `banner.png` becomes instead the picture of the
  banner, docs/readme/source/banner-shot.webp.
- `<name>.mp4`: a short screen recording, already cut, as
  `adb shell screenrecord` writes it. It becomes the animated
  docs/readme/screenshots/<name>.webp, with rounded corners.

The banner (banner.html) is then rendered to docs/readme/banner.webp, and the
social preview of the GitHub repository to docs/readme/social-preview.png.

Set CHROME and FFMPEG to the programs' paths if they are not found.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

SOURCE = Path(__file__).resolve().parent
README_PICTURES = SOURCE.parent
REPOSITORY = README_PICTURES.parent.parent
SCREENSHOTS = README_PICTURES / "screenshots"
BANNER_SHOT = SOURCE / "banner-shot.webp"

# A screenshot keeps the size of the TV screen, so it stays sharp on a
# high-density display.
SCREEN_SIZE = (1920, 1080)
# Radius of the corners, and width and color of the edge, at the size of the
# screen. The edge is the one of the posters at rest: white, 6 %
# (ScreenOneColors.edge).
SCREEN_RADIUS = 28
EDGE_WIDTH = 2
EDGE_COLOR = (255, 255, 255, 15)

# The motion preview: half the size of the screen, 25 frames per second.
MOTION_WIDTH = 960
MOTION_FPS = 25
MOTION_QUALITY = 72

# The banner, in CSS pixels, rendered at twice its size.
BANNER_SIZE = (1280, 560)
BANNER_SCALE = 2
BANNER_RADIUS = 24 * BANNER_SCALE

# The social preview GitHub shows when the repository is shared: 1280 x 640,
# under 1 MB, in PNG or JPEG.
SOCIAL_SIZE = (1280, 640)

WEBP_QUALITY = 88


def find_program(variable: str, names: tuple[str, ...], places: tuple[str, ...]) -> str:
    """Returns the path of a program: [variable], then [names] on the PATH, then [places]."""
    candidates = [os.environ.get(variable, "")]
    candidates += [shutil.which(name) or "" for name in names]
    candidates += list(places)
    for candidate in candidates:
        if candidate and Path(candidate).is_file():
            return candidate
    sys.exit(f"{names[0]} was not found: set {variable} to its path.")


def find_chrome() -> str:
    """Returns the path of Google Chrome, or of Microsoft Edge."""
    return find_program(
        "CHROME",
        ("google-chrome", "chromium", "chrome"),
        (
            r"C:\Program Files\Google\Chrome\Application\chrome.exe",
            r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
            "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        ),
    )


def find_ffmpeg() -> str:
    """Returns the path of FFmpeg, from the PATH or from the imageio-ffmpeg package."""
    try:
        import imageio_ffmpeg  # noqa: PLC0415 - optional: only one way to get FFmpeg.

        bundled = (imageio_ffmpeg.get_ffmpeg_exe(),)
    except ImportError:
        bundled = ()
    return find_program("FFMPEG", ("ffmpeg",), bundled)


def render(page: Path, size: tuple[int, int], scale: int) -> Image.Image:
    """Renders [page] in a headless browser window of [size] CSS pixels."""
    with tempfile.TemporaryDirectory() as folder:
        output = Path(folder) / "page.png"
        subprocess.run(
            [
                find_chrome(),
                "--headless=new",
                "--disable-gpu",
                "--hide-scrollbars",
                # The page loads the fonts of design_system from the disk.
                "--allow-file-access-from-files",
                # Lets the fonts and the pictures load before the capture.
                "--virtual-time-budget=5000",
                f"--force-device-scale-factor={scale}",
                f"--window-size={size[0]},{size[1]}",
                f"--screenshot={output}",
                page.as_uri(),
            ],
            check=True,
            capture_output=True,
        )
        with Image.open(output) as picture:
            return picture.convert("RGBA")


def corner_mask(size: tuple[int, int], radius: int) -> Image.Image:
    """The opaque area of a picture of [size] with rounded corners."""
    width, height = size
    # Drawn four times larger, then reduced: smooth corners.
    factor = 4
    mask = Image.new("L", (width * factor, height * factor), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, width * factor - 1, height * factor - 1), radius * factor, fill=255
    )
    return mask.resize(size, Image.Resampling.LANCZOS)


def edge_line(size: tuple[int, int], radius: int, width: int) -> Image.Image:
    """The thin light edge of a picture of [size] with rounded corners."""
    factor = 4
    line = Image.new("RGBA", (size[0] * factor, size[1] * factor), (0, 0, 0, 0))
    inset = width * factor // 2
    ImageDraw.Draw(line).rounded_rectangle(
        (inset, inset, size[0] * factor - 1 - inset, size[1] * factor - 1 - inset),
        radius * factor - inset,
        outline=EDGE_COLOR,
        width=width * factor,
    )
    return line.resize(size, Image.Resampling.LANCZOS)


def rounded(picture: Image.Image, radius: int, edge: bool = False) -> Image.Image:
    """Rounds the corners of [picture], with a thin light edge if [edge]."""
    result = picture.convert("RGBA")
    mask = corner_mask(picture.size, radius)
    result.putalpha(ImageChops.multiply(result.getchannel("A"), mask))
    if edge:
        result = Image.alpha_composite(result, edge_line(picture.size, radius, EDGE_WIDTH))
    return result


def build_screenshot(capture: Path) -> None:
    """Turns the screen capture [capture] into a picture of the README."""
    with Image.open(capture) as picture:
        if picture.size != SCREEN_SIZE:
            sys.exit(f"{capture.name}: {picture.size}, expected {SCREEN_SIZE}.")
        if capture.stem == "banner":
            target, result = BANNER_SHOT, picture.convert("RGB")
        else:
            target = SCREENSHOTS / f"{capture.stem}.webp"
            result = rounded(picture, SCREEN_RADIUS, edge=True)
    result.save(target, "WEBP", quality=WEBP_QUALITY, method=6)
    print(target.relative_to(REPOSITORY).as_posix())


def build_motion(recording: Path) -> None:
    """Turns the screen recording [recording] into an animated picture of the README."""
    scale = MOTION_WIDTH / SCREEN_SIZE[0]
    size = (MOTION_WIDTH, round(SCREEN_SIZE[1] * scale))
    radius = round(SCREEN_RADIUS * scale)
    target = SCREENSHOTS / f"{recording.stem}.webp"
    with tempfile.TemporaryDirectory() as folder:
        mask = Path(folder) / "mask.png"
        edge = Path(folder) / "edge.png"
        corner_mask(size, radius).save(mask)
        edge_line(size, radius, max(1, round(EDGE_WIDTH * scale))).save(edge)
        subprocess.run(
            [
                find_ffmpeg(),
                "-loglevel", "error",
                "-y",
                "-i", str(recording),
                "-loop", "1", "-i", str(mask),
                "-loop", "1", "-i", str(edge),
                "-filter_complex",
                f"[0:v]fps={MOTION_FPS},scale={size[0]}:{size[1]}:flags=lanczos,format=rgba[video];"
                "[1:v]format=gray[mask];"
                "[video][mask]alphamerge=shortest=1[rounded];"
                "[rounded][2:v]overlay=shortest=1:format=auto,format=yuva420p",
                "-an",
                "-c:v", "libwebp_anim",
                "-quality", str(MOTION_QUALITY),
                "-compression_level", "6",
                "-loop", "0",
                str(target),
            ],
            check=True,
        )
    print(target.relative_to(REPOSITORY).as_posix())


def build_banner() -> None:
    """Renders the banner of the README, and the social preview."""
    page = SOURCE / "banner.html"
    banner = rounded(render(page, BANNER_SIZE, BANNER_SCALE), BANNER_RADIUS)
    banner.save(README_PICTURES / "banner.webp", "WEBP", quality=WEBP_QUALITY, method=6)
    print("docs/readme/banner.webp")

    social = render(page, SOCIAL_SIZE, 1).convert("RGB")
    social.save(README_PICTURES / "social-preview.png", "PNG", optimize=True)
    print("docs/readme/social-preview.png")


def main() -> None:
    if len(sys.argv) > 2:
        sys.exit(__doc__)
    if len(sys.argv) == 2:
        captures = Path(sys.argv[1])
        SCREENSHOTS.mkdir(exist_ok=True)
        for capture in sorted(captures.glob("*.png")):
            build_screenshot(capture)
        for recording in sorted(captures.glob("*.mp4")):
            build_motion(recording)
    if not BANNER_SHOT.is_file():
        sys.exit(f"{BANNER_SHOT.relative_to(REPOSITORY).as_posix()} is missing: the banner shows it.")
    build_banner()


if __name__ == "__main__":
    main()
