#!/bin/sh
# Capture App Store screenshots from the Simulator using the invented demo song.
# Does not talk to App Store Connect.
#
#   scripts/capture-appstore-screenshots.sh
set -eu
cd "$(dirname "$0")/.."

OUT=docs/appstore/screenshots
mkdir -p "$OUT" build
[ -f Config/Local.xcconfig ] || cp Config/Local.xcconfig.example Config/Local.xcconfig
xcodegen generate >/dev/null

RUNTIME="${LYRICAR_SCREENSHOT_RUNTIME:-com.apple.CoreSimulator.SimRuntime.iOS-27-2}"

boot_named() {
  name="$1"
  type="$2"
  udid="$(xcrun simctl list devices | awk -v n="$name" -F '[()]' '$0 ~ n {print $2; exit}')"
  if [ -z "$udid" ]; then
    udid="$(xcrun simctl create "$name" "$type" "$RUNTIME")"
  fi
  xcrun simctl boot "$udid" >/dev/null 2>&1 || true
  xcrun simctl bootstatus "$udid" -b >/dev/null
  printf '%s\n' "$udid"
}

strip_alpha() {
  src="$1"
  dest="$2"
  swift - "$src" "$dest" <<'SWIFT'
import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let src = CommandLine.arguments[1]
let dest = CommandLine.arguments[2]
guard let img = NSImage(contentsOfFile: src),
      let tiff = img.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let cg = rep.cgImage else { fatalError("load \(src)") }
let w = cg.width, h = cg.height
let cs = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                          space: cs, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fatalError("ctx") }
ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
guard let out = ctx.makeImage() else { fatalError("out") }
let url = URL(fileURLWithPath: dest) as CFURL
guard let destImg = CGImageDestinationCreateWithURL(url, UTType.png.identifier as CFString, 1, nil) else { fatalError("dest") }
CGImageDestinationAddImage(destImg, out, [kCGImagePropertyHasAlpha: false] as CFDictionary)
guard CGImageDestinationFinalize(destImg) else { fatalError("finalize") }
SWIFT
}

capture_device() {
  label="$1"
  type="$2"
  udid="$(boot_named "Lyricar $label" "$type")"
  xcodebuild -project Lyricar.xcodeproj -scheme Lyricar -configuration Release \
    -destination "id=$udid" -derivedDataPath build/screenshots \
    CODE_SIGNING_ALLOWED=NO build >/tmp/lyricar-screenshot-build.log
  app="build/screenshots/Build/Products/Release-iphonesimulator/Lyricar.app"
  xcrun simctl uninstall "$udid" dev.adatepe.lyricar 2>/dev/null || true
  bundle="$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")"
  xcrun simctl install "$udid" "$app"
  xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true

  shot() {
    name="$1"
    shift
    # Fresh install so a previous guest-demo flag cannot leak into the next shot.
    xcrun simctl uninstall "$udid" "$bundle" >/dev/null 2>&1 || true
    xcrun simctl install "$udid" "$app"
    xcrun simctl launch "$udid" "$bundle" "$@" >/dev/null
    sleep 8
    raw="/tmp/lyricar-$label-$name.png"
    dest="$OUT/${label}-${name}.png"
    tries=0
    while [ "$tries" -lt 4 ]; do
      xcrun simctl io "$udid" screenshot "$raw"
      strip_alpha "$raw" "$dest"
      size="$(wc -c < "$dest" | tr -d ' ')"
      [ "$size" -gt 120000 ] && break
      tries=$((tries + 1))
      sleep 2
    done
    xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
  }

  shot connect
  shot karaoke-midnight -LyricarDemo -LyricarDemoSong -LyricarDemoStart 28 -lyricMode Karaoke -LyricarTheme midnight
  shot focus-motorsport -LyricarDemo -LyricarDemoSong -LyricarDemoStart 34 -lyricMode Focus -LyricarTheme motorsport
  shot verse-neon -LyricarDemo -LyricarDemoSong -LyricarDemoStart 30 -lyricMode Verse -LyricarTheme neon
  shot karaoke-night-drive -LyricarDemo -LyricarDemoSong -LyricarDemoStart 32 -lyricMode Karaoke -LyricarTheme idrive

  xcrun simctl shutdown "$udid" || true
}

# Required: Dynamic Island medium. Also large (6.9) and Face ID large (6.5) for completeness.
capture_device 6.3-medium com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro
capture_device 6.9-large com.apple.CoreSimulator.SimDeviceType.iPhone-18-Pro-Max
capture_device 6.5-faceid com.apple.CoreSimulator.SimDeviceType.iPhone-14-Plus

echo "Wrote screenshots to $OUT"
ls -l "$OUT"
