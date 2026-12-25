# Xvfb（xorg-server 21.1.16-1.3+deb13u4）

随包的 `lib/arm64-v8a/liblx6web0000.so` 是在 Debian 13 arm64 上，用 Debian 源包加 `xvfb.patch` 编译的 Xvfb。

- 改动（2026-12-23）：`dix/devices.c` 的虚拟指针从 2 根轴加到 4 根，后两根是竖向、横向滚动轴，每格 120。其余未改。
- 源包：Debian trixie 的 xorg-server 21.1.16-1.3+deb13u4，地址和 SHA-256 见上级目录 dsc-files.tsv。
- 编译：装好 `deps.sh` 列的依赖，把源包三个文件和本目录放在一起，运行 `build.sh`。
- 许可：沿用 xorg-server 的 MIT／X11 等许可，全文见 copyright.zip 中 xvfb 对应的条目。本补丁按同样条款提供。
- 本版文件 SHA-256：`2f165254883de5aa8e1d3e9fc76dea62d07d8bcb87886685635bdccad8879d08`
