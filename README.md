# Workfield 1.0.0（8）屏内 Linux 开源材料

应用标识 `com.kai.focuspod.suite`。请先核对安装包 SHA-256。同一版本码可能对应不同构建。

| 安装包 SHA-256 | 对应材料 |
| --- | --- |
| `687b305d9f4cc452bcd67b0387978f262480bc502439e203bc5746815ffa8fbd` | 本目录，2026-12-25，RC3H 应用构建提交 `75f1d8e193419b364bcb6fc22a932188e5967a8e` |
| 2026-12-19 早期构建 | [保留的旧版材料](https://github.com/KAidhdhd/workfield-oss/tree/bc03175f7f1539f3838593f8aed82598405e2291) |

[第三方声明](third_party/linux/NOTICE.zh-CN.txt) · [书面源码承诺](third_party/linux/SOURCE-OFFER.zh-CN.txt) · [索取与报错](https://github.com/KAidhdhd/workfield-oss/issues)

## 取得同版源码

1. 在仓库根目录运行 `sha256sum -c SHA256SUMS`。进入 [third_party/linux](third_party/linux/)，按[核验说明](third_party/linux/README.md)取源。在该目录执行 `python3 -B sources.py --fetch` 可取齐全部 Debian 源归档。也可从[文件表](third_party/linux/source-files.tsv)按版本逐项下载，用 [SHA-256](third_party/linux/archives.sha256) 校验。无需访问其他私有仓库。
2. 从 [Debian 包表](third_party/linux/debian.tsv) 的 source 和 source_version 确认源码包名及完整版本。RC3H-apt 标出本次客体中已装的 404 个包。表中另有其他运行层、历史记录和构建依赖。下载目录里仅提供入口的软件不代表已随包分发。
3. [构建、修改和替换](third_party/linux/BUILD.md)涵盖 [PRoot、loader 与 talloc](third_party/linux/proot/)、[拼音接口和上游](third_party/linux/pinyin/)及 [Xvfb 补丁](third_party/linux/xorg-server/)。构建方法和已验证的范围见相应章节。

链接失效、摘要不符或需同版材料，请在 Issues 提供应用版本、安装包摘要及所需组件。请勿公开个人信息、设备数据或收件地址。
