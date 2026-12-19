#!/bin/bash
# Run inside the private cloud build directory. Use NATIVE_ONLY=1 to omit host PRoot.
set -euo pipefail
umask 077
test "$(df -Pk . | awk 'NR==2{print $4}')" -gt 8388608
: >sources.tsv
fetch() {
    local dest=$1 sha=$2 bytes=$3 url=$4
    if ! test -s "$dest"; then
        curl -fLsS --proto '=https' --retry 2 --max-filesize "$bytes" --max-time 900 "$url" -o "$dest.part"
        echo "$sha  $dest.part" | sha256sum -c -
        mv "$dest.part" "$dest"
    fi
    echo "$sha  $dest" | sha256sum -c -
    test "$(wc -c <"$dest")" -eq "$bytes"
    printf '%s\t%s\t%s\t%s\n' "$dest" "$bytes" "$sha" "$url" >>sources.tsv
}
echo 313522956f1b189a231ae26e06b345c323eb8f44 >termux.sha
fetch termux.tar.gz 06910966d9435c7ca8b4e12d17f7064adedb8128f693249a3e5cf83d7f28f130 453934 "https://codeload.github.com/termux/proot/tar.gz/$(cat termux.sha)"
fetch talloc.tar.gz dc46c40b9f46bb34dd97fe41f548b0e8b247b77a918576733c528e83abd854dd 684092 https://download.samba.org/pub/talloc/talloc-2.4.3.tar.gz
fetch ndk.zip 601246087a682d1944e1e16dd85bc6e49560fe8b6d61255be2829178c8ed15d9 663956036 https://dl.google.com/android/repository/android-ndk-r27d-linux.zip
if [ "${NATIVE_ONLY:-0}" != 1 ]; then
    echo 25dc6a3134891f98a79f57ce1c2c1b23ff15cad1 >proot-me.sha
    fetch proot-me.tar.gz 6adb0d808dad47d66f503d6d5a699b455ac1a0a519b905378be4ffc0af92f40e 253615 "https://codeload.github.com/proot-me/proot/tar.gz/$(cat proot-me.sha)"
    tar xf proot-me.tar.gz
fi
tar xf termux.tar.gz
tar xf talloc.tar.gz
test -x android-ndk-r27d/toolchains/llvm/prebuilt/linux-x86_64/bin/clang || unzip -q ndk.zip 'android-ndk-r27d/toolchains/llvm/prebuilt/linux-x86_64/*'
