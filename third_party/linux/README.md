# 获取 Linux 组件源码

[NOTICE](NOTICE.zh-CN.txt) · [源码承诺](SOURCE-OFFER.zh-CN.txt) · [构建与重链](BUILD.md)

[apps.tsv](apps.tsv) 列出 31 条主包映射。seed 表示预置，local 表示本地启用，source 表示目录资源。请以实际安装包界面为准。[debian.tsv](debian.tsv) 覆盖构建和运行各层，含历史和开发依赖，583 条记录合为 [367 个源版本](source-versions.tsv)。其中 13 条仅见于旧锁或开发头文件清单。按 copyright_sha256 在 [copyright.zip](copyright.zip) 查找相应版权原文。图标见 [credits.tsv](credits.tsv)，图标路径相对于 APK 的 assets/market/。

## 下载与核验

在 Linux 的全新工作副本中，从本目录执行。需 Python 3.9 或更新版本、curl 和 GNU coreutils。先核仓库文件，再获取源归档。完整下载为 2,332,389,661 字节，请预留下载和构建空间。

```sh
sha256sum -c SHA256SUMS
python3 -B sources.py --fetch
sha256sum -c archives.sha256
```

已下载时省略 `--fetch`，脚本重新核对内容。只取一组时，例如 `python3 -B sources.py --fetch 7zip '25.01+dfsg-1~deb13u2'`。也可手工下载并按 archive/path 放置，同一 .dsc 的文件保持在同一目录。已存在而未通过校验的文件需先移到别处。脚本不会替换成其他版本。

[source-files.tsv](source-files.tsv) 含每一件的 SHA-256、长度、源码包名和版本、快照地址、镜像及版本页。快照地址按 20261217T235959Z 编列。[verified-downloads.tsv](verified-downloads.tsv) 记录 2026-12-19 实际取到并核对内容的来源，下载器优先用该地址。快照是备用地址，未逐条实取。主仓 356 版 1,134 件、安全仓 11 版 42 件，逐文件核对 SHA-256、字节数和 .dsc 声明的 Source、Version、Checksums-Sha256 清单。请取齐 367 个 .dsc 所列的 809 个配套文件，包括多个上游归档、签名或补丁。每版本合计 2 至 7 件。

若上述位置不可用，请按[书面承诺](SOURCE-OFFER.zh-CN.txt)联系取得同版文件，使用同一 SHA-256 清单复核。请勿在 Issues 留个人信息。
