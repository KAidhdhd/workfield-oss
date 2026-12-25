# libwfpinyin

The Chinese pinyin engine used by Workfield's in-screen Linux windows. It is a small C++/JNI wrapper (`wfp.cpp`) around
[libime](https://github.com/fcitx/libime), built as one shared library. The app loads it at run time and calls five functions:
`open`, `query`, `learn`, `save`, `close`.

Everything in `libwfpinyin.so` is available under the LGPL, version 2.1 or later. The full text is in `LICENSES/`.
`SOURCES.md` lists every part, its version, licence and origin.

## Build

You need Linux on x86-64, Android NDK r27c, and the sources from `SOURCES.md` unpacked like this:

    SRC/libime     libime_1.1.10+dict20250327.orig.tar.xz
    SRC/fcitx5     fcitx5_5.1.12.orig.tar.xz
    SRC/zstd       libzstd_1.5.7+dfsg.orig.tar.xz
    SRC/include    boost/ and fmt/ headers

    NDK=/path/to/android-ndk-r27c ./build.sh SRC OUT

`OUT/libwfpinyin.so` is the result. To use a changed version, replace `lib/arm64-v8a/libwfpinyin.so` in the APK,
align it with `zipalign -P 16 4` and sign the APK with your own key. Only the five functions in `export.map` must stay the same.

What a person types stays on the headset. The library opens no network connection and writes only the words it has learned,
into the folder the app gives it.
