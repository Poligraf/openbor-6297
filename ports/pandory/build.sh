#!/bin/sh
# Build OpenBOR for the Pandory DX and stage the package folder.
#   sh ports/pandory/build.sh [--sdk /opt/pandorydx] [--deps <dir>] [--out <dir>]
# Needs: the Pandory toolchain checkout (Linaro GCC 6.3.1 + libraries_from_pandoradx) and a folder of the
# libraries the device lacks (libvorbis, libogg, libvpx, libpng16 with headers: see ports/pandory/README.md).
set -e
HERE=$(cd "$(dirname "$0")/../.." && pwd)
SDK=/opt/pandorydx
DEPS=""
OUT="$HERE/build/pandory"
while [ $# -gt 0 ]; do
    case "$1" in
        --sdk)  SDK="$2"; shift 2;;
        --deps) DEPS="$2"; shift 2;;
        --out)  OUT="$2"; shift 2;;
        *) echo "unknown option: $1" >&2; exit 2;;
    esac
done
[ -n "$DEPS" ] || DEPS="$SDK/ports/.cache/openbor-deps"
[ -d "$SDK/existing_toolchain_gcc_6.3.1_linaro" ] || { echo "no Pandory toolchain at $SDK" >&2; exit 1; }
[ -f "$DEPS/lib/libvorbisfile.so.3" ] || { echo "missing libraries in $DEPS/lib (see the README)" >&2; exit 1; }
# libvpx.so.12 needs the decoder ABI 12 (VPX_CODEC 4 + IMAGE 5 + DECODER 3). Older headers make vpx_codec_dec_init fail.
IMG=$(sed -n 's/^#define VPX_IMAGE_ABI_VERSION *(\([0-9]*\)).*/\1/p' "$DEPS/include/vpx/vpx_image.h" | head -1)
[ "$((4 + ${IMG:-0} + 3))" = 12 ] || { echo "libvpx headers in $DEPS/include are not ABI 12 (image ABI '${IMG:-?}')" >&2; exit 1; }
[ -f "$DEPS/include/SDL.h" ] || [ -d "$SDK/ports/.cache/sdl207/include" ] || { echo "no SDL 2.0.7 headers" >&2; exit 1; }

# Build in a copy: the make writes object files, and the source tree stays clean.
rm -rf "$OUT/engine" && mkdir -p "$OUT"
cp -r "$HERE/engine" "$OUT/engine"
rm -f "$OUT/engine/OpenBOR" "$OUT/engine/OpenBOR.elf"
cd "$OUT/engine"
make BUILD_PANDORYDX=1 PANDORYDX_SDK="$SDK" PANDORYDX_DEPS="$DEPS" -j"$(nproc)"
TC="$SDK/existing_toolchain_gcc_6.3.1_linaro/bin/arm-linux-gnueabihf"

# Package folder: the game's own folder plus its bundled libraries (real files, not links).
PKG="$OUT/package/pandory/openbor"
rm -rf "$OUT/package" && mkdir -p "$PKG/libs" "$OUT/package/roms_pandory/scripts"
cp OpenBOR.elf "$OUT/OpenBOR.unstripped.elf"
"$TC-strip" OpenBOR.elf -o "$PKG/OpenBOR"
chmod 755 "$PKG/OpenBOR"
for L in libvorbisfile.so.3 libvorbis.so.0 libogg.so.0 libvpx.so.12 libpng16.so.16; do
    cp -L "$DEPS/lib/$L" "$PKG/libs/$L"
done
cp "$HERE/ports/pandory/openbor.sh" "$OUT/package/roms_pandory/scripts/openbor.sh"
chmod 755 "$OUT/package/roms_pandory/scripts/openbor.sh"
cp "$HERE/ports/pandory/device-README.txt" "$PKG/README.txt"
cp "$HERE/LICENSE" "$PKG/LICENSE.txt"
echo "staged: $PKG"
echo "unstripped copy (for crash addresses): $OUT/OpenBOR.unstripped.elf"
