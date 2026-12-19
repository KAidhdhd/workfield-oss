#!/bin/sh
set -eu
cd "$(dirname "$0")"
[ "$#" = 2 ] || { echo 'build-deb.sh SOURCE EXACT_VERSION' >&2; exit 2; }
test "$(dpkg --print-architecture)" = arm64
test "$(id -u)" != 0
dsc=$(awk -F '\t' -v name="$1" -v ver="$2" 'NR>1 && $1==name && $2==ver {print $3; n++} END {if(n!=1)exit 1}' dsc.tsv)
tmp=$(mktemp -d "$PWD/build-deb.XXXXXXXX")
echo "Output in $tmp"
dpkg-source -x "$dsc" "$tmp/source"
cd "$tmp/source"
dpkg-checkbuilddeps
dpkg-buildpackage -b -us -uc
