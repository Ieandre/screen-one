#!/bin/bash
# Assembles libmpv, the engine of the player on macOS, into
# <output>/Mpv.xcframework: one dynamic library, Mpv.framework, for the Macs
# with Apple chips and the Macs with Intel chips (DECISIONS.md, point 9).
#
#   build_libmpv.sh <output>
#
# MPVKit (github.com/mpvkit/MPVKit) builds a recent mpv and FFmpeg for Apple
# systems, with an LGPL version, but only as static libraries. They are
# downloaded as libmpv.lock lists them, each checked by its SHA-256, then
# linked into one dynamic library that keeps only mpv's functions (mpv_*):
# the app loads it as media_kit expects, Mpv.framework/Mpv, and it stays a
# separate file that anyone can replace, as the LGPL asks.
#
# The archives are kept in SCREEN_ONE_LIBMPV_CACHE, by default in the cache
# folder of the user. The output is made again only when libmpv.lock, this
# script or the licenses change.
#
# Runs on macOS, with Xcode.

set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <output>" >&2
  exit 64
fi

# The real folder: the app reaches this package through a symbolic link.
here="$(cd "$(dirname "$0")" && pwd -P)"
licenses="$here/../../../licenses"
notice="$here/../../../libmpv/macos.md"
output="$1"
lock="$here/libmpv.lock"

# The oldest macOS the app runs on: the same as the app's
# (MACOSX_DEPLOYMENT_TARGET) and as MPVKit's.
macos_min=12.0

stamp_name=".screen_one_$(cat "$lock" "$0" "$notice" "$licenses"/*.txt | shasum -a 256 | cut -c1-16)"
if [ -f "$output/$stamp_name" ] && [ -d "$output/Mpv.xcframework" ]; then
  exit 0
fi

cache="${SCREEN_ONE_LIBMPV_CACHE:-$HOME/Library/Caches/org.screenone.build/libmpv}"
mkdir -p "$cache"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# The static library of the macOS part of an unpacked xcframework: the
# binary of its framework, or its .a file.
library_of() {
  local slice
  slice="$(find "$1" -maxdepth 2 -type d -name 'macos-*' | head -n 1)"
  if [ -z "$slice" ]; then
    echo "error: $(basename "$1") has no part for macOS." >&2
    return 1
  fi
  local framework
  framework="$(find "$slice" -maxdepth 1 -type d -name '*.framework' | head -n 1)"
  if [ -n "$framework" ]; then
    local name
    name="$(basename "$framework" .framework)"
    if [ -f "$framework/Versions/A/$name" ]; then
      echo "$framework/Versions/A/$name"
    else
      echo "$framework/$name"
    fi
  else
    find "$slice" -maxdepth 1 -type f -name '*.a' | head -n 1
  fi
}

mpv=""
others=()
while read -r name url sha256; do
  case "$name" in '' | '#'*) continue ;; esac
  # The release tag in the name: two releases may share a file name.
  archive="$cache/$(basename "$(dirname "$url")")-$(basename "$url")"
  if [ ! -f "$archive" ] || ! echo "$sha256  $archive" | shasum -a 256 -c --status; then
    echo "Downloading $name"
    curl -fsSL --retry 3 -o "$archive.part" "$url"
    if ! echo "$sha256  $archive.part" | shasum -a 256 -c --status; then
      rm -f "$archive.part"
      echo "error: $name is not the archive expected: its SHA-256 differs." >&2
      exit 1
    fi
    mv "$archive.part" "$archive"
  fi
  # Only the macOS part, without its headers.
  unzip -q -o "$archive" '*/macos-*' -x '*/Headers/*' -d "$work/$name"
  library="$(library_of "$work/$name")"
  if [ -z "$library" ]; then
    echo "error: no library in the macOS part of $name." >&2
    exit 1
  fi
  if [ -z "$mpv" ]; then
    mpv="$library"
  else
    others+=("$library")
  fi
done <"$lock"

echo "Linking Mpv.framework"
sdk="$(xcrun --sdk macosx --show-sdk-path)"
swift_toolchain="$(dirname "$(xcrun --find swiftc)")/../lib/swift/macosx"
printf '_mpv_*\n' >"$work/exported"

mkdir -p "$work/Mpv.framework/Versions/A/Resources"
# mpv's Swift parts call the Swift libraries of macOS; the libraries of the
# other parts, as MPVKit's Package.swift lists them, and what MoltenVK and
# mpv's Cocoa parts use. Those the library does not use are left out.
xcrun clang -dynamiclib \
  -arch arm64 -arch x86_64 \
  -mmacosx-version-min="$macos_min" \
  -install_name @rpath/Mpv.framework/Versions/A/Mpv \
  -compatibility_version 1 -current_version 1 \
  -Wl,-force_load,"$mpv" "${others[@]}" \
  -Wl,-exported_symbols_list,"$work/exported" \
  -Wl,-dead_strip -Wl,-dead_strip_dylibs \
  -L"$sdk/usr/lib/swift" -L"$swift_toolchain" -Wl,-rpath,/usr/lib/swift \
  -framework AppKit -framework ApplicationServices -framework AudioToolbox \
  -framework AVFoundation -framework Carbon -framework Cocoa \
  -framework CoreAudio -framework CoreFoundation -framework CoreGraphics \
  -framework CoreImage -framework CoreMedia -framework CoreServices \
  -framework CoreText -framework CoreVideo -framework Foundation \
  -framework IOKit -framework IOSurface -framework MediaPlayer \
  -framework Metal -framework OpenGL -framework QuartzCore \
  -framework Security -framework SystemConfiguration -framework VideoToolbox \
  -lbz2 -lc++ -lexpat -liconv -lresolv -lxml2 -lz \
  -o "$work/Mpv.framework/Versions/A/Mpv"

version="$(grep -E '^Libmpv ' "$lock" | sed -E 's|.*/download/([^/]+)/.*|\1|')"
cat >"$work/Mpv.framework/Versions/A/Resources/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleExecutable</key>
	<string>Mpv</string>
	<key>CFBundleIdentifier</key>
	<string>org.screenone.app.libmpv</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>Mpv</string>
	<key>CFBundlePackageType</key>
	<string>FMWK</string>
	<key>CFBundleShortVersionString</key>
	<string>$version</string>
	<key>CFBundleVersion</key>
	<string>1</string>
	<key>LSMinimumSystemVersion</key>
	<string>$macos_min</string>
</dict>
</plist>
PLIST
# Its licenses travel with it, into the app.
mkdir -p "$work/Mpv.framework/Versions/A/Resources/Licenses"
cp "$notice" "$work/Mpv.framework/Versions/A/Resources/Licenses/libmpv.md"
cp "$licenses"/*.txt "$work/Mpv.framework/Versions/A/Resources/Licenses/"
ln -s A "$work/Mpv.framework/Versions/Current"
ln -s Versions/Current/Mpv "$work/Mpv.framework/Mpv"
ln -s Versions/Current/Resources "$work/Mpv.framework/Resources"

# Only mpv's functions are seen from outside.
if ! nm -gU "$work/Mpv.framework/Mpv" | grep -q ' _mpv_create$'; then
  echo "error: Mpv.framework does not give mpv_create." >&2
  exit 1
fi

rm -rf "$output"
mkdir -p "$output"
xcodebuild -create-xcframework \
  -framework "$work/Mpv.framework" \
  -output "$output/Mpv.xcframework" >/dev/null

# The folder media_kit_video looks for Mpv.framework in, at build time.
slice="$(cd "$output/Mpv.xcframework" && find . -maxdepth 1 -type d -name 'macos-*' | head -n 1)"
mkdir -p "$output/.symlinks/mpv"
ln -s "../../Mpv.xcframework/${slice#./}" "$output/.symlinks/mpv/macos"

touch "$output/$stamp_name"
echo "Mpv.framework ready: $version"
