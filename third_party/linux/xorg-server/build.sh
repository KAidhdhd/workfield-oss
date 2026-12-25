set -eu
export LC_ALL=C SOURCE_DATE_EPOCH=1766102400
cd "$(dirname "$0")"
out=$PWD
awk '/^Checksums-Sha256:/{a=1;next}/^Files:/{a=0}a{print $1"  "$3}' *.dsc | sha256sum -c -
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
dpkg-source -x --no-check ./*.dsc "$d/x"
cd "$d/x"
if [ -f debian/patches/series ] && ! [ -d .pc ]; then
 while read -r p ignored; do case "$p" in '#'*|'') continue;; esac; patch -s -p1 < "debian/patches/$p"; done <debian/patches/series
fi
patch -p1 < "$out/xvfb.patch"
export CFLAGS="-O2 -fstack-protector-strong -D_FORTIFY_SOURCE=2 -fPIE -ffile-prefix-map=$d=."
export LDFLAGS="-Wl,-z,relro,-z,now,-z,max-page-size=65536 -pie"
# Match the shipping root, which contains no libbsd or libtirpc.
mkdir "$d/pc"
for f in /usr/lib/aarch64-linux-gnu/pkgconfig/*.pc; do
    case "$f" in */libbsd*.pc) continue;; esac
    ln -s "$f" "$d/pc/"
done
export PKG_CONFIG_LIBDIR="$d/pc:/usr/share/pkgconfig"
meson setup b --prefix=/usr --buildtype=release -Dxorg=false -Dxnest=false -Dxvfb=true -Dglamor=false -Dudev=false -Dudev_kms=false -Dsystemd_logind=false -Dxselinux=true -Dsecure-rpc=false -Dlibunwind=true -Ddocs=false -Ddevel-docs=false -Dsha1=libnettle -Dxkb_bin_dir=/usr/bin -Dxkb_dir=/usr/share/X11/xkb -Dxkb_output_dir=/var/lib/xkb
ninja -j3 -C b hw/vfb/Xvfb
strip -o "$out/liblx6web0000.so" b/hw/vfb/Xvfb
