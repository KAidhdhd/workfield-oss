# What libwfpinyin.so is made of

All upstream sources are used unmodified. SHA-256 is of the file as published by Debian 13 (trixie).

| Part | Version | Licence | Source | SHA-256 |
|---|---|---|---|---|
| libime | 1.1.10 | LGPL-2.1-or-later | libime_1.1.10+dict20250327.orig.tar.xz, https://github.com/fcitx/libime | 91cbe6fc62a51825a74377b77b12bddc429fcb4f3b6f8a8f42fc96836fee3aa0 |
| KenLM, as bundled in libime | – | LGPL-2.1-or-later, with BSD-3-Clause, MIT and public-domain files | same archive, src/libime/core/kenlm | same |
| fcitx-utils (11 files of fcitx5) | 5.1.12 | LGPL-2.1-or-later | fcitx5_5.1.12.orig.tar.xz, https://github.com/fcitx/fcitx5 | 09d7e98a6498136839983caa4b8c1df752deb6933a984e6390557602cab357a0 |
| Zstandard | 1.5.7 | BSD-3-Clause | libzstd_1.5.7+dfsg.orig.tar.xz, https://github.com/facebook/zstd | 0c092ef267edce57ba7f3f2645c861f72eaf5e76273c6c3632869423464b90a5 |
| Boost, headers only | 1.83 | BSL-1.0 | libboost1.83-dev_1.83.0-4.2_amd64.deb | 1f11fc6fb2ffe9378a0f0ebc8f2fd9223fb958b4a40bb9381c67a8857d947ca3 |
| {fmt}, headers only | 10.1.1 | MIT | libfmt-dev_10.1.1+ds1-4_amd64.deb | c084df80e2842bc57157e8def529f4ca6bc8743d005550b56a5ef96c9bc92f0f |
| libc++, static | NDK r27c | Apache-2.0 WITH LLVM-exception | Android NDK r27c | – |
| wfp.cpp, export.map, build.sh | – | LGPL-2.1-or-later | this folder | – |

## Data files the app loads with it

Both are the files Debian builds from the same libime source package. They are not modified.

| File | Built from | Licence | Upstream |
|---|---|---|---|
| sc.dict | dict-20250327.tar.zst | LGPL-2.1-or-later | https://download.fcitx-im.org/data/dict-20250327.tar.zst |
| zh_CN.lm | lm_sc.arpa-20250113.tar.zst | LGPL-2.1-or-later | https://download.fcitx-im.org/data/lm_sc.arpa-20250113.tar.zst |
