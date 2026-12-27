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

要随发布自动附上独立时间戳，请在推送到 `main` 后用下面的命令发布。需要 Bash、Git、OpenSSL、curl、GNU sha256sum 和已登录的 [GitHub CLI](https://cli.github.com/)。示例中的标签和更新说明可自行替换。

```sh
tools/publish.sh 2026-12-28.1 "填写本版更新说明和前一版链接"
```

脚本核对本地与线上版本，申请并验证时间戳，将 `SHA256SUMS` 与 `timestamp.tsr` 作为附件一并发布。申请或校验失败时停止发布。加上 `--check` 可只走检查流程。直接从网页发布时，GitHub 自动生成签名证明。另有 [Actions 工作流](https://github.com/LostPatrol/research/actions/workflows/timestamp.yml) 在发布后获取 FreeTSA 时间戳，将清单和回执保存在 [timestamps 分支](https://github.com/LostPatrol/research/tree/timestamps) 的 `releases/<发布 ID>/` 目录。发布 ID 可用 `gh release view 2026-12-28.1 --json databaseId --jq .databaseId` 查询。若独立时间戳服务暂不可用，可以在工作流页面选择 Run workflow 并填写已发布标签补签。补签时间以实际签发时间为准。

## 核验独立时间戳

在对应版本的干净工作副本根目录运行以下命令。示例适用于命令行发布附带的回执。网页版发布时，从上面的回执目录下载两个文件，并把 `proof` 指向该目录，跳过 `gh release download`。下载回执后，先核验签名与清单，再核对实际文件，最后查看签发时间。

```sh
proof=$(mktemp -d)
gh release download 2026-12-28.1 --repo LostPatrol/research --dir "$proof" -p SHA256SUMS -p timestamp.tsr
openssl ts -verify -CAfile tools/freetsa.pem -data "$proof/SHA256SUMS" -in "$proof/timestamp.tsr"
sha256sum --check --quiet "$proof/SHA256SUMS"
openssl ts -reply -text -in "$proof/timestamp.tsr"
```

[首次整合的独立回执](https://github.com/LostPatrol/research/tree/timestamps/initial) 存放在单独的 `timestamps` 分支，覆盖[初始目录提交](https://github.com/LostPatrol/research/tree/a94aa2be2131c9cea44bf772676a1e0f6af1d1d5)。核验该快照时，先签出该提交，将回执的两个文件下载到同一目录，并让 `proof` 指向此目录。

可从 [FreeTSA 官网](https://freetsa.org/files/cacert.pem) 独立核对根证书。SHA-256 指纹为 `A6:37:9E:7C:EC:C0:5F:AA:3C:BF:07:60:13:D7:45:E3:27:BB:BA:A3:8C:0B:9A:F2:24:69:D4:70:1D:18:AA:BC`。

时间戳可用于核对某个版本的文件在签发时已存在。它无法单独证明作者身份、研究优先权或论文结论的正确性。
