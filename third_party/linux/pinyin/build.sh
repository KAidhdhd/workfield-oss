#!/bin/bash
# SPDX-License-Identifier: LGPL-2.1-or-later
# Builds libwfpinyin.so (arm64, Android 15) from the unmodified upstream sources and wfp.cpp.
# usage: NDK=/path/to/android-ndk-r27c ./build.sh SRC OUT
#   SRC holds the unpacked sources listed in SOURCES.md: libime/ fcitx5/ zstd/ include/ (boost and fmt headers)
set -eu
SRC=$(cd "$1" && pwd); mkdir -p "$2"; OUT=$(cd "$2" && pwd); HERE=$(cd "$(dirname "$0")" && pwd)
BIN=$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin; CXX=$BIN/aarch64-linux-android35-clang++; CC=$BIN/aarch64-linux-android35-clang
OBJ=$OUT/obj; GEN=$OUT/gen; rm -rf "$OBJ" "$GEN"; mkdir -p "$OBJ" "$GEN/libime/core" "$GEN/libime/pinyin" "$GEN/fcitx-utils"
# No path of the building machine may end up in the library, so anyone gets the same bytes.
MAP="-ffile-prefix-map=$SRC/libime/= -ffile-prefix-map=$SRC/fcitx5/src/lib/=fcitx/ -ffile-prefix-map=$SRC/zstd/lib/=zstd/ -ffile-prefix-map=$SRC/include/= -ffile-prefix-map=$GEN/=gen/ -ffile-prefix-map=$HERE/="
FLAGS="-O2 -fPIC -fvisibility=hidden -ffunction-sections -fdata-sections -DNDEBUG -w $MAP"
for d in LIBIME_INSTALL_PKGDATADIR LIBIME_INSTALL_LIBDATADIR FCITX_INSTALL_LIBDIR FCITX_INSTALL_BINDIR FCITX_INSTALL_DATADIR FCITX_INSTALL_PKGDATADIR \
  FCITX_INSTALL_ADDONDIR FCITX_INSTALL_LOCALEDIR FCITX_INSTALL_LIBEXECDIR FCITX_INSTALL_LIBDATADIR; do echo "#define $d \"\""; done > "$GEN/config.h"
# CMake would generate these; every symbol stays inside the one library.
for m in core/libimecore:LIBIMECORE pinyin/libimepinyin:LIBIMEPINYIN; do printf '#pragma once\n#define %s_EXPORT\n#define %s_NO_EXPORT\n#define %s_DEPRECATED\n' "${m#*:}" "${m#*:}" "${m#*:}" > "$GEN/libime/${m%:*}_export.h"; done
printf '#pragma once\n#define FCITXUTILS_EXPORT\n#define FCITXUTILS_NO_EXPORT\n#define FCITXUTILS_DEPRECATED\n#define FCITXUTILS_DEPRECATED_EXPORT\n' > "$GEN/fcitx-utils/fcitxutils_export.h"
INC="-DFMT_HEADER_ONLY -I$GEN -I$GEN/libime/core -I$GEN/libime/pinyin -I$GEN/fcitx-utils -I$SRC/libime/src -I$SRC/fcitx5/src/lib -I$SRC/include -I$SRC/zstd/lib"
K=$SRC/libime/src/libime/core/kenlm
one() { local o=$OBJ/$(echo "${1#"$SRC"/}" | tr '/.' '__').o; "${@:2}" -c "$1" -o "$o"; }; export -f one; export OBJ SRC
{
  find "$K/lm" "$K/util" -name '*.cc' | grep -vE 'test|main|/(builder|filter|interpolate|stream|wrappers|common)/' | sed "s#\$# $CXX -std=c++14 $FLAGS -DKENLM_MAX_ORDER=3 -DHAVE_CLOCKGETTIME -I$K $INC#"
  ls "$SRC"/libime/src/libime/core/*.cpp "$SRC"/libime/src/libime/pinyin/*.cpp | sed "s#\$# $CXX -std=c++20 $FLAGS -DKENLM_MAX_ORDER=3 -I$K $INC#"
  for s in standardpath log stringutils cutf8 utf8 connectableobject misc fs inputbuffer unixfd element; do echo "$SRC/fcitx5/src/lib/fcitx-utils/$s.cpp $CXX -std=c++20 $FLAGS $INC"; done
  find "$SRC"/zstd/lib/common "$SRC"/zstd/lib/compress "$SRC"/zstd/lib/decompress -name '*.c' | sed "s#\$# $CC $FLAGS -DZSTD_DISABLE_ASM -I$SRC/zstd/lib#"
} > "$OUT/list"
xargs -P "${JOBS:-8}" -L 1 bash -c 'one "$@"' _ < "$OUT/list"
$CXX -std=c++20 $FLAGS $INC -c "$HERE/wfp.cpp" -o "$OBJ/wfp.o"
$CXX -shared -static-libstdc++ -Wl,--gc-sections -Wl,-z,max-page-size=16384 -Wl,--no-undefined -Wl,--exclude-libs,ALL \
  -Wl,--version-script="$HERE/export.map" -Wl,-soname,libwfpinyin.so -Wl,--build-id=sha1 "$OBJ"/*.o -llog -lm -ldl -o "$OUT/libwfpinyin.so"
"$BIN/llvm-strip" --strip-unneeded "$OUT/libwfpinyin.so"; sha256sum "$OUT/libwfpinyin.so"
