# 获取 Linux 组件源码

[声明](NOTICE.zh-CN.txt) · [源码承诺](SOURCE-OFFER.zh-CN.txt) · [构建与重链](BUILD.md) · [版本](../../README.md)

[应用表](apps.tsv)保留 36 条主包映射，包含历史和开发层，不用作当前目录或可用性清单。[软件包表](debian.tsv)的 719 条记录包括当前客体、其他层、历史与构建依赖。RC3V（1.0.4）、RC3U（1.0.3）、RC3S（1.0.2）、RC3N（1.0.1）和 RC3M（1.0.0）共用下列两组记录。scope 中的 RC3M-apt 对应随附客体 apt.zip 的 404 个实装包，逐包按 copyright_sha256 在 [copyright.zip](copyright.zip) 内取同名 .txt。404 件及 RC3M-web-additions 标出的 16 条浏览器补充声明均有原文。旧 xim-lock 的 7 份开发包版权文件已从同版本、同摘要的 Debian 二进制包补入。719 条均可按摘要查原文。

## 下载与核验

在 Linux 的干净工作副本中运行以下命令。需要 Python 3.9 或更高版本、curl 和 GNU coreutils。源归档总计 3,256,881,058 字节，另需解包及构建空间。

```sh
sha256sum -c SHA256SUMS
python3 -B sources.py --fetch
sha256sum -c archives.sha256
```

已下载时省略 `--fetch`。只取单个版本时，可用 `python3 -B sources.py --fetch xorg-server '2:21.1.16-1.3+deb13u4'`。也可以按 archive/path 将同一版本的文件放入同一目录。请先移走损坏文件再重取，勿换用新版本。

[源版本表](source-versions.tsv)覆盖 426 个 Debian 源版本，另含拼音库使用的 libime 与 fcitx5，共 428 版。[文件表](source-files.tsv)列出 428 个 .dsc 和 950 个对应文件，共 1,378 件。[.dsc 索引](dsc-files.tsv)与 [SHA-256 表](dsc.sha256)可单独使用。主仓 1,329 件，安全仓 49 件。已按 .dsc 内 Source、Version、Checksums-Sha256 和配套文件字节数逐组核对。

[下载地址表](verified-downloads.tsv)列出与本地核验原件对应的下载位置。复用的上游缓存和备用快照地址未在本次逐个联网复测。若上游失效，按[书面承诺](SOURCE-OFFER.zh-CN.txt)申请补供同版文件。

## 组件与入口

- [拼音组件来源](pinyin/SOURCES.md)及[替换方法](pinyin/README.md)。词典和语言模型的源数据在 libime 源归档内。
- [Xvfb](xorg-server/README.md) 的 .dsc 见 dsc-files.tsv，另两件见 source-files.tsv。三个文件与 build.sh 同目录。
- Debian Chromium、chromium-common、chromium-l10n 采用 156.0.8078.159-1~deb13u1。版权见 copyright.zip。
- [图标表](credits.tsv)对应安装包的 assets/market/icon-notices/credits.tsv。应用目录及网站图标另见安装包 assets/notices/catalog-B/credits.tsv 和 assets/notices/icons-B-extra/NOTICE.txt。
