#!/bin/sh
# Packs the Android (bionic) FEX built by build.sh as a Linux-runtime emulator package for linux.json.
#
#   ./package.sh <build output: FEX FEXServer> <FEX source checkout used> <FEX tag> <package of the FEX release that supplies the thunks> [output folder]
#   e.g. ./package.sh out ~/work/src FEX-2611 fex-2610-linux-aarch64.tar.zst .
#
# What goes into the package (one folder; the app's installer flattens it into files/linux-emulators/<id>):
#   bin/FEX, bin/FEXServer        the patched bionic build (FEXOfflineCompiler is not shipped)
#   share/fex-emu/GuestThunks/    the x86-64 side of the GPU thunks, laid over the root filesystem's libraries
#   share/fex-emu/ThunksDB.json   where each thunk is laid over
#   share/doc/                    FEX's licence and copyright, and BUILD.json (tag, commit, patches, toolchain)
# The host side of the thunks (libvulkan-host.so) is not in the package: the app ships a matching bionic build of it, and the
# bionic session stages it next to FEX. FEX's thunk sources did not change between FEX-2610 and the tag packed here (only their
# CMake files did), so the guest thunks of the older FEX release package (which the PPA build there made) are the same code; compare
# the ThunkLibs folder of the two tags before taking this shortcut for another version.
#
# Prints the linux.json entry.
set -e
BUILD=${1:?folder with FEX and FEXServer}
SRC=${2:?FEX source checkout}
TAG=${3:?FEX tag, e.g. FEX-2611}
THUNKS=${4:?FEX release package (tar.zst) that supplies GuestThunks and ThunksDB.json}
OUT=${5:-$PWD}
HERE=$(cd "$(dirname "$0")" && pwd)

VERSION=${TAG#FEX-}
NAME="fex-$VERSION-bionic-aarch64"
WORK=$(mktemp -d)
mkdir -p "$OUT" "$WORK/$NAME/bin" "$WORK/$NAME/share/fex-emu" "$WORK/$NAME/share/doc" "$WORK/thunks"

cp "$BUILD/FEX" "$BUILD/FEXServer" "$WORK/$NAME/bin/"
chmod 755 "$WORK/$NAME/bin/"*
zstd -dc "$THUNKS" | tar -x -C "$WORK/thunks"
T=$(find "$WORK/thunks" -mindepth 1 -maxdepth 1 -type d | head -1)
cp -R "$T/share/fex-emu/GuestThunks" "$WORK/$NAME/share/fex-emu/GuestThunks"
cp "$T/share/fex-emu/ThunksDB.json" "$WORK/$NAME/share/fex-emu/"
cp "$SRC/LICENSE" "$WORK/$NAME/share/doc/FEX-LICENSE"
[ -e "$T/share/doc/fex-emu-copyright" ] && cp "$T/share/doc/fex-emu-copyright" "$WORK/$NAME/share/doc/fex-emu-copyright"

COMMIT=$(git -C "$SRC" rev-parse HEAD 2>/dev/null || git -C "$SRC" rev-parse "$TAG" 2>/dev/null || echo unknown)
PATCHES=""
for patch in "$HERE"/patches/*.patch; do
  n=$(basename "$patch")
  [ -e "$HERE/patches/$TAG/$n.skip" ] && continue
  [ -e "$HERE/patches/$TAG/$n" ] && n="$TAG/$n"
  PATCHES="$PATCHES\"$n\","
done
cat > "$WORK/$NAME/share/doc/BUILD.json" <<JSON
{
  "emulator": "fex",
  "version": "$VERSION",
  "abi": "bionic",
  "tag": "$TAG",
  "commit": "$COMMIT",
  "patches": [${PATCHES%,}],
  "script": "scripts/linux/fex-bionic/build.sh",
  "toolchain": "Android NDK r29 (29.0.14206865), android-28, Release, no LTO, no jemalloc, tuned armv8.4-a generic",
  "thunks": "GuestThunks and ThunksDB.json from $(basename "$THUNKS")"
}
JSON

(cd "$WORK" && COPYFILE_DISABLE=1 tar -cf - "$NAME" | zstd -19 -T0 -q -o "$OUT/$NAME.tar.zst")
SHA=$(shasum -a 256 "$OUT/$NAME.tar.zst" | cut -d' ' -f1)
SIZE=$(wc -c < "$OUT/$NAME.tar.zst" | tr -d ' ')
echo "$OUT/$NAME.tar.zst  $SIZE bytes"
cat <<JSON

{
  "id": "fex-$VERSION",
  "name": "FEX",
  "emulator": "fex",
  "version": "$VERSION",
  "channel": "prerelease",
  "url": "https://github.com/skynetigor/winlator-skynet-components/releases/download/linux-fex-$VERSION/$NAME.tar.zst",
  "sha256": "$SHA",
  "size": $SIZE
}
JSON
