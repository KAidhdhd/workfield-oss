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

## Xvfb 的两根滚动轴

2026 年 12 月 23 日，我们在 Debian xorg-server 2:21.1.16-1.3+deb13u4 的 dix/devices.c 为 Xvfb 虚拟指针增加纵向、横向滚动轴。随包文件为 lib/arm64-v8a/liblx6web0000.so。补丁沿用上游对应文件的许可，版权原文按 xvfb 对应记录见 copyright.zip。源包的 .dsc 见 dsc-files.tsv，原始归档和 Debian 差分见 source-files.tsv。

1. 按源名 xorg-server 和上述完整版本在 [dsc-files.tsv](dsc-files.tsv) 找到 .dsc，在 [source-files.tsv](source-files.tsv) 取同版 .orig.tar.gz 和 .diff.gz。按表核对三份的长度与 SHA-256。
2. 在 Debian 13 arm64 的独立目录中复制 [xorg-server](xorg-server/) 的 README.md、deps.sh、build.sh 和 xvfb.patch，三份源包文件与脚本同级。把三个源文件直接放进含 build.sh 和 xvfb.patch 的 xorg-server/ 目录。进入该目录，以管理员权限运行 `sh deps.sh` 安装依赖，回到普通用户后运行 `sh build.sh`。脚本验证 .dsc 中的摘要、解包、应用补丁并编译 Xvfb。
3. 产物名为 liblx6web0000.so。原版文件摘要见 [Xvfb 记录](xorg-server/README.md)。自行修改并重编时，以新产物替换自有构建中的对应 arm64-v8a 文件，再重新打包、对齐和签名。

## 中文拼音库

中文拼音输入使用独立的 libwfpinyin.so。接口代码和组合库按 LGPL-2.1-or-later 提供。可按许可修改、替换，并为调试这些修改进行逆向工程。接口源码、导出表、上游版本、词库、语言模型和许可见 pinyin/。

按 [SOURCES.md](pinyin/SOURCES.md) 核对上游版本，在 Linux x86-64 按 [README.md](pinyin/README.md) 准备 libime、fcitx5、Zstandard 和 Boost、fmt 头文件。使用 Android NDK r27c 在 pinyin/ 中运行 `NDK=/path/to/android-ndk-r27c bash build.sh SRC OUT`。可修改 wfp.cpp，保留 export.map 列出的接口，重新链接后用 OUT/libwfpinyin.so 替换 APK 中 lib/arm64-v8a/libwfpinyin.so，重新对齐并使用自己的证书签名。不同签名不能直接覆盖原安装。

## 对照本版构建

本次屏内客体的文件树在安装包 assets/lx1221/apt.zip 中。解压后按 lx6-links 记录还原链接。通过 var/lib/dpkg/status 定位包和版本，按 debian.tsv 查找对应源码，保留权限与相对路径。浏览器层在 assets/lx6/web.zip，程序映射至 lib/arm64-v8a/，其中 Chromium 主程序 liblx6web0450.so 的 SHA-256 为 `144f78e3cd29d0a060f20d488d83a6e338a63a6bbed7536001fc86fe72df2f93`。前文的 root.bin 与 root.tsv 说明对应 G4 层。

### 拼音构建输入

在本目录用 sources.py 取得以下三个版本。将各自的 .orig.tar.xz 解压并去掉最外层目录，依次置于一个空目录 SRC 下的 libime、fcitx5、zstd。原始包名、程序集和许可见 [pinyin/SOURCES.md](pinyin/SOURCES.md)。

```sh
python3 -B sources.py --fetch libime '1.1.10+dict20250327-1'
python3 -B sources.py --fetch fcitx5 '5.1.12-2'
python3 -B sources.py --fetch libzstd '1.5.7+dfsg-1'
```

[Boost 头文件](https://deb.debian.org/debian/pool/main/b/boost1.83/libboost1.83-dev_1.83.0-4.2_amd64.deb) 与 [fmt 头文件](https://deb.debian.org/debian/pool/main/f/fmtlib/libfmt-dev_10.1.1+ds1-4_amd64.deb) 的 SHA-256 见 SOURCES.md。用 dpkg-deb -x 分别解包，将 usr/include/boost 和 usr/include/fmt 放入 SRC/include/。从 pinyin/ 用 bash 运行脚本，传入实际 NDK 目录和无空格的绝对输入输出路径。OUT 应使用空目录。

上游 libime 归档已含以下两个可修改的数据源。相应转换工具和参数见该源包 data/CMakeLists.txt。修改后以同名文件替换 assets/ime/ 下的成品。

| 源数据 | 源 SHA-256 | 成品 | 成品 SHA-256 |
|---|---|---|---|
| data/dict-20250327.tar.zst | 7ca6be4754c0d4c27ba7702c0dce651659bd2ca1faa5cbf2848d81a0053c8c13 | sc.dict | 2a3d0ae1f66567b9b61c7f348da090394374a7140ed7a601b12a6fca5ee575cc |
| data/lm_sc.arpa-20250113.tar.zst | ee83ecf20d52e8bccdba4cf6cd57183d53c257713a5eb77ee3a63d50fc3796dd | zh_CN.lm | 6befd99fc39dc4eb8ba4410d24109fe73b94ee4655fa252ba739cbc308e349a7 |

本版 libwfpinyin.so 的 SHA-256 为 `9faeb7fa037b25f9c63f2e854b5fc4fc84ab38368398d5bcb6e7a1f9eeb221a2`。wfp.cpp 与构建输入仅相差首行许可标记，export.map 一致。首次构建把 libime 的 src、fcitx5 的 src/lib、zstd 的 lib 分别放在 src、fcitx、zstd，按相对文件名将斜线和点换成下划线再加 .o，最后按对象名顺序链接。公开脚本从完整源码树生成配置头、编译并重链，目录布局、头文件准备和对象名与首次构建有差异。公开脚本试编件 SHA-256 为 `9052a97eaa7e6c3a61c82fb95313b5b879fff817999c88e7485b7d68aefa0c02`。已提供源码和重链方法，尚未复现与本版完全相同的二进制。

## tawcroot

RC3V、RC3U、RC3S、RC3N 与 RC3M 的 `lib/arm64-v8a/libtawcroot.so` 共 184640 字节，SHA-256 为 `37f1857331b9ee4e8d5f946add0d8aae96c6fc59b9ad73288aeacddb5993a558`。相对 RC3H 的 `f006f7595780a0930b643ebd8011daea2c8000d43edb4137fdb73898c8047fda`，仅改 `tawcroot/src/main.c`，增加 `--window-of` 让应用和同窗显示服务使用相同的共享内存标识。版权与 MIT 许可见 [NOTICE](NOTICE.zh-CN.txt)。
以下为相对 RC3H 的增量，非完整源码。为保留空行，以竖线表示上下文行的首个空格。在本目录执行 `sed -n '/^~~~text$/,/^~~~$/p' BUILD.md | sed '1d;$d;s/^|/ /' > window-of.patch`，核对 SHA-256 为 `fc7a237c6391708ba05d70b1eac1ed722f50a15ee55f054c73b06aeda8ac58fb`。在 RC3H 源目录使用 `patch -p1`，输入该补丁。修改前后 main.c 的 SHA-256 分别为 `5255115c369215a3d25fbbae71f2d47ce86ef08b9cd84036f902a745b51c6669`、`eafbef337f42e72fd52606f17edc51253d71ac10d38c9d76f79860b67013ec09`。

~~~text
--- a/tawcroot/src/main.c
+++ b/tawcroot/src/main.c
@@ -177,11 +177,26 @@
|	size_t      n_binds   = 0;
|	int         cmd_start = -1;
|	int         new_session = 0, app_user = 0, window = 0;
+	long        window_owner = 0;
|
|	int i = 1;
|	while (i < argc) {
|		if (tawc_streq(argv[i], "--")) { cmd_start = i + 1; break; }
|		if (tawc_streq(argv[i], "--window")) { window = 1; ++i; continue; }
+		if (tawc_streq(argv[i], "--window-of")) {
+			/* Join the IPC namespace of a running --window launch: an app
+			 * and its private X server must agree on SysV ids for MIT-SHM. */
+			if (i + 1 >= argc) usage(2);
+			const char *d = argv[i + 1];
+			long owner = 0;
+			while (*d >= '0' && *d <= '9' && owner <= 0x7fffffff)
+				owner = owner * 10 + (*d++ - '0');
+			if (*d || owner < 2 || owner > 0x7fffffff) usage(2);
+			window_owner = owner;
+			window = 1;
+			i += 2;
+			continue;
+		}
|		if (tawc_streq(argv[i], "--app-user")) { app_user = 1; ++i; continue; }
|		if (tawc_streq(argv[i], "-s")) {
|			new_session = 1;
@@ -215,8 +230,13 @@
|
|	tawcroot_rootfs_init(rootfs, bind_specs, n_binds);
|	if (window) {
-		long pid = tawc_getpid();
+		long pid = window_owner ? window_owner : tawc_getpid();
|		long born = tawcroot_window_birth(pid);
+		/* Never invent a namespace for an owner that is gone or hidden. */
+		if (window_owner && born <= 0) {
+			tawc_io_str("tawcroot: window owner is not running\n");
+			tawc_exit_group(95);
+		}
|		tawcroot_ipc_set_key(IPC_WINDOW_TAG | (uint32_t)pid,
|				     born > 0 ? (uint64_t)born : 0);
|	}
~~~
