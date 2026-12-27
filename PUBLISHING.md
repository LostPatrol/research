# 版本与存证

同一篇论文有修订时，更新原路径的 PDF 和相应补充材料。在 Release 说明中写明变动、适用条件和前一版链接。形成独立论文时，另建文件并添加目录条目。原仓库的 [历史记录](HISTORY.md) 保留首次整合时的内容。

## 发布

1. 将论文和目录的修改提交到 `main`。
2. 在 [Releases](https://github.com/LostPatrol/research/releases/new) 为该提交新建标签，例如 `2026-12-28.1`。需要附加的文件在草稿阶段传好。
3. 发布后，GitHub 锁定标签和附件，并为该版本生成签名证明。后续修订使用新标签。[GitHub 不可变发布说明](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases)

用 GitHub CLI 核验发布证明。将以下示例中的标签换成要核验的版本。

```sh
gh release verify 2026-12-28.1 --repo LostPatrol/research
```

## 独立时间戳

[FreeTSA](https://freetsa.org/index_en.php) 按 RFC 3161 对文件清单的摘要签发时间戳。清单包含 Git 引用、提交和该版本所有跟踪文件的 SHA-256。另传的 Release 附件由 GitHub 的发布证明覆盖。服务只接收清单摘要和请求参数。

在对应版本的干净工作副本根目录，指定存证目录后运行以下命令。第一步核验签名与清单，第二步核对实际文件，第三步查看签发时间。

```sh
openssl ts -verify -CAfile tools/freetsa.pem -data "$proof/SHA256SUMS" -in "$proof/timestamp.tsr"
sha256sum --check --quiet "$proof/SHA256SUMS"
openssl ts -reply -text -in "$proof/timestamp.tsr"
```

可从 [FreeTSA 官网](https://freetsa.org/files/cacert.pem) 独立核对根证书。SHA-256 指纹为 `A6:37:9E:7C:EC:C0:5F:AA:3C:BF:07:60:13:D7:45:E3:27:BB:BA:A3:8C:0B:9A:F2:24:69:D4:70:1D:18:AA:BC`。

时间戳可用于核对某个版本的文件在签发时已存在。它无法单独证明作者身份、研究优先权或论文结论的正确性。
