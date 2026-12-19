# 修改、构建、安装与重新链接

## Debian 与客体文件

构建从锁定的 Debian 13 arm64 和 all 包中选取文件，沿用 Debian 源包中的打包规则与补丁。按 [README](README.md) 先下载并核对目标版本。使用隔离的 Debian 13 arm64 环境、普通用户、dpkg-dev、build-essential、Debian 维护者公钥环和该版本所需构建依赖。示例在本目录运行。

```sh
python3 -B sources.py --fetch 7zip '25.01+dfsg-1~deb13u2'
sh build-deb.sh 7zip '25.01+dfsg-1~deb13u2'
```

脚本按 dsc.tsv 定位对应源，执行 dpkg-source -x、dpkg-checkbuilddeps 及 dpkg-buildpackage -b -us -uc。若缺依赖，按源包 debian/control 安装后在输出目录的 source 子目录继续。可在该目录修改并重新编译，用 `dpkg-deb -x 包名.deb 新目录` 提取修改件。

打包时将选中的 ELF 与普通数据分开。原生文件放入 arm64-v8a 原生库目录，运行时从 nativeLibraryDir 经 PRoot 映射至客体路径。普通数据按 root.tsv 的 f 行顺序连续写入 root.bin，目录和链接由表记录。配置调整包括中文输入法和字体、GTK 缓存、文件管理器、办公用户配置及会话启动和退出脚本。保留各层的绑定表和内容校验。重建修改件时同步修改路径、长度、依赖和 SHA-256 后重新构建，保留原校验流程。

## Termux PRoot、加载器和静态 talloc

在 Linux x86_64 全新可写副本中操作，准备 8 GiB 以上可用空间、Python 3、make、curl、tar、unzip、sed 和 GNU coreutils。使用随附的两个原始归档和校验固定的 Android NDK r27d。PRoot 与加载器共用 [Termux 源码](proot/termux.tar.gz)，loader 位于 src/loader/。[talloc 2.4.3](proot/talloc.tar.gz) 来自 Samba。[上游记录](proot/upstream.tsv) 列出地址、长度和摘要。

```sh
cd proot
NATIVE_ONLY=1 bash scripts/sources.sh
# 如需替换或修改 talloc，此时编辑解出的 talloc-2.4.3，再运行下一条。
NATIVE_ONLY=1 bash scripts/native.sh
sha256sum native/libproot.so native/libloader.so
```

2026-12-16 为 ashmem_memfd.c 补充 string.h。脚本使用 scripts/replace.h 编译 talloc.c，生成静态库 libtalloc.a，编译 64 位 loader，按符号表计算偏移，再链接独立的 PRoot 可执行程序。修改库后请从干净副本重新执行，包括重新链接 PRoot。仅替换一个动态库不会改变静态链接的 talloc。

## 安装

在具备同版应用构建输入的独立工程中，将这两个产物按原名放入模块所引用的 jniLibs/arm64-v8a/，在 APK 中对应 lib/arm64-v8a/libproot.so 和 lib/arm64-v8a/libloader.so。按工程输入更新校验记录。用 JDK 17 执行 `./gradlew assembleRelease`，用 Android 构建工具核对 16 KiB 对齐并以自己的测试密钥签名，运行 `apksigner verify 已签名.apk` 和 `adb install 已签名.apk`，在独立测试设备进入 Linux 工作区。不同签名请使用独立测试环境，勿覆盖已有安装或清除用户数据。

第三方材料支持单独构建及重链上述组件，不含应用宿主工程、签名材料或场景资源。需要修改或安装材料时可按[源码承诺](SOURCE-OFFER.zh-CN.txt)索取。
