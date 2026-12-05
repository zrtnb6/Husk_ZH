#!/usr/bin/env bash
# The Developer Disk Image the built-in StikJIT helper mounts before it
# attaches. StikJIT otherwise downloads it from GitHub on the spot, over the
# phone's own network, and a route that cannot reach github.com fails the
# mount with "Failed to download Developer Disk Image". Bundling the files
# into the helper means the first mount needs no network at all: the helper
# seeds its Library/StikJIT/DDI cache from its own resources.
#
# About 16 MB in total, so this is cheap to carry. The Cryptex format is
# version-independent -- one copy serves every supported iOS release -- unlike
# the older per-version PersonalizedImages.
#
# Sizes are deliberately *not* pinned: the directory this comes from is updated
# whenever Apple ships a new image (804,946 -> 804,097 bytes for the manifest
# alone between two runs), and a pinned number turns a routine upstream update
# into a red build. What is checked instead is the shape of what arrived: the
# manifest has to parse as a plist and carry a product version, the image has to
# be an image and not an HTML error page, and the three metadata files have to
# be there. The real sizes are written to build/ddi-sizes.txt, and the packaging
# step asserts the IPA carries exactly those bytes.
#
# Idempotent: files already present and still validating are left alone, so a
# resumed CI run pays nothing for them.
set -euo pipefail

HUSK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$HUSK_ROOT/src/app/HuskJITHelper/Resources/DDI"
STAMP="$HUSK_ROOT/build/ddi-sizes.txt"
BASE="https://github.com/doronz88/DeveloperDiskImage/raw/refs/heads/main/PersonalizedImages/Xcode_iOS_DDI_Cryptex"

FILES='
BuildManifest.plist
Image.dmg
Image.dmg.cryptex_info
Image.dmg.root_hash
Image.dmg.trustcache
'

# Anything smaller than this is a truncation or a redirect page, not an image.
MIN_IMAGE_BYTES=10000000

size_of() {
    wc -c < "$1" | tr -d '[:space:]'
}

# A downloaded set is only accepted as a whole: either every file checks out,
# or the run stops and nothing is shipped.
validate() {
    local manifest=""
    while read -r name; do
        [ -n "$name" ] || continue
        local f="$DEST/$name"
        if [ ! -f "$f" ]; then
            echo "missing $name" >&2
            return 1
        fi
        local size
        size="$(size_of "$f")"
        if [ "$size" -lt 1 ]; then
            echo "$name is empty" >&2
            return 1
        fi
        if [ "$name" = "Image.dmg" ] && [ "$size" -lt "$MIN_IMAGE_BYTES" ]; then
            echo "Image.dmg is only $size bytes" >&2
            return 1
        fi
        manifest="$f"
    done <<< "$FILES"

    # A binary or XML plist, and one that actually describes an OS build.
    python3 - "$DEST/BuildManifest.plist" <<'PY'
import plistlib, sys
try:
    with open(sys.argv[1], "rb") as fh:
        d = plistlib.load(fh)
except Exception as e:
    print("BuildManifest.plist does not parse: %s" % e, file=sys.stderr)
    raise SystemExit(1)
if not isinstance(d, dict) or "ProductVersion" not in d:
    print("BuildManifest.plist has no ProductVersion", file=sys.stderr)
    raise SystemExit(1)
print("    manifest: iOS %s (%s)" % (d.get("ProductVersion"), d.get("ProductBuildVersion")))
PY
    return 0
}

mkdir -p "$DEST" "$(dirname "$STAMP")"

if validate 2>/dev/null; then
    echo "==> DDI already present and valid, not fetching"
else
    for attempt in 1 2 3 4 5; do
        echo "==> fetching the Developer Disk Image (attempt $attempt)"
        ok=1
        while read -r name; do
            [ -n "$name" ] || continue
            out="$DEST/$name"
            curl -fsSL --retry 3 --retry-delay 2 --retry-all-errors \
                 -o "$out.part" "$BASE/$name" || { ok=0; break; }
            mv "$out.part" "$out"
            echo "    $name $(size_of "$out") bytes"
        done <<< "$FILES"

        if [ "$ok" = 1 ] && validate; then
            break
        fi

        rm -f "$DEST"/*.part "$DEST"/BuildManifest.plist "$DEST"/Image.dmg \
              "$DEST"/Image.dmg.cryptex_info "$DEST"/Image.dmg.root_hash \
              "$DEST"/Image.dmg.trustcache
        if [ "$attempt" = 5 ]; then
            echo "error: the Developer Disk Image could not be fetched intact" >&2
            exit 1
        fi
        sleep 5
    done
fi

# The sizes this build actually has, for the step that inspects the IPA.
: > "$STAMP"
while read -r name; do
    [ -n "$name" ] || continue
    printf '%s %s\n' "$name" "$(size_of "$DEST/$name")" >> "$STAMP"
done <<< "$FILES"

echo "--- $DEST ---"
ls -l "$DEST"
echo "--- $STAMP ---"
cat "$STAMP"
