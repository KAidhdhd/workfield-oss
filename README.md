# Workfield 1.0.4、1.0.3、1.0.2、1.0.1 与 1.0.0 屏内 Linux 开源材料

应用标识 `com.kai.focuspod.suite`。请先核对安装包 SHA-256。RC3V（1.0.4）、RC3U（1.0.3）、RC3S（1.0.2）、RC3N（1.0.1）与 RC3M（1.0.0）的版本码均为 8，五个版本共用本目录的开源组件、补丁、许可原文和构建说明。

| 安装包 SHA-256 | 对应材料 |
| --- | --- |
| `dd6bd965572e282f69f875b3f59cd34c081aea41521da78389e9b3e222bfa35b` | 本目录，2026-12-26，RC3V 参赛提交 `9a02ee615e7e5d4ec9997b25988fa9603030da00` |
| `54609b342da2c2f8d59e33f5078876aafd50e2e808b103ae6236cfa4d390e9b5` | 本目录，2026-12-26，RC3U 参赛提交 `7d25907efcf707eb518f6b9c19cd2478e004731b` |
| `971edbecd708b650c725cc74ed242383231cfbbe1a47eacdfd84db850fd62301` | 本目录，2026-12-26，RC3S 参赛提交 `7ad4f5e689b5a1566a554c9b0036eda8d16e38a2` |
| `da7fac83d59b41b7fd921edccb8a3b6f9157e2593b14c4328d00ae0c6b36b24e` | 本目录，2026-12-26，RC3N 参赛提交 `1a581286b2cbd4b1761fc5f27b38675a4794de75` |
| `f467d3af82a0b01cc884aa5b041b285cbcc5d60a30c45bcd287b9e2611c7dab1` | 本目录，2026-12-26，RC3M 参赛提交 `759c3c151df847fa87d3bed41a6a72eed135553a` |
| `687b305d9f4cc452bcd67b0387978f262480bc502439e203bc5746815ffa8fbd` | 已提交的 RC3H，沿用同一批 Debian 源码，tawcroot 不应用本次补丁。应用构建提交 `75f1d8e193419b364bcb6fc22a932188e5967a8e` |
| 2026-12-19 早期构建 | [保留的旧版材料](https://github.com/KAidhdhd/workfield-oss/tree/bc03175f7f1539f3838593f8aed82598405e2291) |

[第三方声明](third_party/linux/NOTICE.zh-CN.txt) · [书面源码承诺](third_party/linux/SOURCE-OFFER.zh-CN.txt) · [索取与报错](https://github.com/KAidhdhd/workfield-oss/issues)

## 取得同版源码

1. 在仓库根目录运行 `sha256sum -c SHA256SUMS`。进入 [third_party/linux](third_party/linux/)，按[核验说明](third_party/linux/README.md)取源。在该目录执行 `python3 -B sources.py --fetch` 可取齐全部 Debian 源归档。也可从[文件表](third_party/linux/source-files.tsv)按版本逐项下载，用 [SHA-256](third_party/linux/archives.sha256) 校验。无需访问其他私有仓库。
2. 从 [Debian 包表](third_party/linux/debian.tsv) 的 source 和 source_version 确认源码包名及完整版本。RC3V、RC3U、RC3S、RC3N 与 RC3M 共用 `RC3M-apt` 下的 404 个实装包和 `RC3M-web-additions` 下的 16 条浏览器补充声明。表中另有其他运行层、历史记录和构建依赖。下载目录里仅提供入口的软件不代表已随包分发。
3. [构建、修改和替换](third_party/linux/BUILD.md)涵盖 [PRoot、loader 与 talloc](third_party/linux/proot/)、[拼音接口和上游](third_party/linux/pinyin/)、[Xvfb 补丁](third_party/linux/xorg-server/)及 [tawcroot 的本次改动](third_party/linux/BUILD.md#tawcroot)。构建方法和已验证的范围见相应章节。

链接失效、摘要不符或需同版材料，请在 Issues 提供应用版本、安装包摘要及所需组件。请勿公开个人信息、设备数据或收件地址。
