#!/bin/bash
set -euo pipefail
base=$PWD
export PATH="$PWD/android-ndk-r27d/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH"
android=aarch64-linux-android29-clang
mkdir -p native host
for mode in native host; do
  if [ "$mode" = host ] && [ "${NATIVE_ONLY:-0}" = 1 ]; then continue; fi
  cc=$android
  test "$mode" = native || cc=gcc
  "$cc" -O2 -fPIC -D_GNU_SOURCE -Iscripts -c talloc-2.4.3/talloc.c -o "$mode/talloc.o"
  llvm-ar rcs "$mode/libtalloc.a" "$mode/talloc.o"
  cp talloc-2.4.3/talloc.h "$mode/"
done
(
  cd "proot-$(cat termux.sha)/src"
  grep -q "^#include <string.h>" extension/ashmem_memfd/ashmem_memfd.c || sed -i "1i#include <string.h>" extension/ashmem_memfd/ashmem_memfd.c
  grep -q "L58: include" extension/ashmem_memfd/ashmem_memfd.c || sed -i '1i/* 2026-12-16 L58: include string.h for strcmp and memset declarations on Android. */' extension/ashmem_memfd/ashmem_memfd.c
  export CC=$android LD="$android -Wl,-z,max-page-size=16384" CPPFLAGS="-I$base/native" LDFLAGS="-L$base/native -Wl,-z,max-page-size=16384"
  # Use a 64-bit-only loader. Compute the offset without gawk.
  make -B LD="$LD" HAS_LOADER_32BIT= PROOT_UNBUNDLE_LOADER=/unused loader/loader
  python3 - <<'PY'
import subprocess
syms={x.split()[-1]:int(x.split()[1],16) for x in subprocess.check_output(['llvm-readelf','-Ws','loader/loader'],text=True).splitlines() if x.endswith((' pokedata_workaround',' _start'))}
offset=syms['pokedata_workaround']-syms['_start']
assert abs(offset)<65536
open('loader/loader-info.c','w').write('#include <unistd.h>\nconst ssize_t offset_to_pokedata_workaround=%d;\n'%offset)
PY
  make -j3 LD="$LD" HAS_LOADER_32BIT= PROOT_UNBUNDLE_LOADER=/unused proot
  llvm-strip -o "$base/native/libproot.so" proot
  llvm-strip -o "$base/native/libloader.so" loader/loader
  llvm-readelf -l -d "$base"/native/lib*.so | grep -E 'File:|LOAD |NEEDED|interpreter'
  cat build.h
)
if [ "${NATIVE_ONLY:-0}" = 1 ]; then exit 0; fi
(
  cd "proot-$(cat proot-me.sha)/src"
  export CPPFLAGS="-I$base/host" LDFLAGS="-L$base/host -ltalloc"
  make -j3 HAS_LOADER_32BIT= PKG_CONFIG=true proot
  cp proot "$base/host/proot"
)
(
  mkdir -p host/tm
  cd host/tm
  tar xf ../../termux.tar.gz --strip-components=2 --wildcards "*/src/*"
  export CPPFLAGS="-I$PWD/.." LDFLAGS="-L$PWD/.."
  make -j2 HAS_LOADER_32BIT= PROOT_UNBUNDLE_LOADER="$PWD/loader" proot
)
