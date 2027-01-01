# 引用、版本与存证

## 引用哪一版

| 引用对象 | 推荐链接 |
| --- | --- |
| 一篇预印本的特定版本 | [论文目录](README.md)中对应的 Zenodo 版本 DOI，或使用 [BibTeX](CITATIONS.bib) 中同一 DOI 的条目 |
| 一篇论文的全部版本 | Zenodo 记录的 Versions 栏中的概念 DOI（Concept DOI），它会打开最新版本。参见 [Zenodo 版本说明](https://support.zenodo.org/help/en-gb/1-upload-deposit/97-what-is-doi-versioning) |
| 原稿、证明或复现代码 | [历史记录](HISTORY.md)中的原始文件链接，或目录中源仓库的固定提交 |
| 整个论文集的一次快照 | 本仓库的固定提交或对应的 [GitHub Release](https://github.com/LostPatrol/research/releases) |

首批 16 篇中，随机模型预测控制论文的正文和附录在两处完全相同。其余 15 篇在 Zenodo 版补充了 LostPatrol 署名。核对原稿时使用 GitHub 历史记录中的 SHA-256，核对署名版时使用对应的 Zenodo 记录。

## 维护论文目录

1. 每篇论文占一行。控制类放在 `control/`，数学类放在 `math/`。用稳定的英文小写文件名，如 `paper-name.pdf` 和 `paper-name-supplement.pdf`。附录随正文引用，缺项填 `—`。
2. 从题名、正文和原始提交确认论文身份。一个源仓库可能含多篇论文。复核材料指向对应的固定提交，Zenodo 记录关联相应的原稿和源文件。按[许可范围](LICENSE-SCOPE.md)分别核对论文、附录及代码。
3. 公开后，打开 `https://doi.org/<版本 DOI>`，核对题名、作者、版本、正文和附录。确认 [DataCite](https://commons.datacite.org/) 登记与论文页面一致，再同步更新目录和 BibTeX。尚无公开版本 DOI 时填 `—`，预留的 DOI 仅供内部核对。
4. 修订同一篇论文时沿用原路径，检查附录与正文是否匹配。若 GitHub 先行修订，在 DOI 旁标明它对应的旧版。Zenodo 发布新版后更新目录，为新版分配独立的 BibTeX 引用键，旧键仍指向旧版。独立成果另建条目。[历史记录](HISTORY.md)保留首次整合时的内容。

## 发布 GitHub Release

日常目录和引用更新只需提交到 `main`。需要发布整个仓库的快照时，在 Release 说明中写明变动、适用条件和前一版链接。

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

脚本核对本地与线上版本，申请并验证时间戳，将 `SHA256SUMS` 与 `timestamp.tsr` 作为附件一并发布。申请或校验失败时停止发布。加上 `--check` 仍会向 FreeTSA 申请并核验时间戳，随后退出，不创建标签或 Release。

直接从网页发布时，GitHub 自动生成签名证明。另有 [Actions 工作流](https://github.com/LostPatrol/research/actions/workflows/timestamp.yml) 在发布后获取 FreeTSA 时间戳，将清单和回执保存在 [timestamps 分支](https://github.com/LostPatrol/research/tree/timestamps) 的 `releases/<发布 ID>/` 目录。发布 ID 可用 `gh release view 2026-12-28.1 --json databaseId --jq .databaseId` 查询。若独立时间戳服务暂不可用，可以在工作流页面选择 Run workflow 并填写已发布标签补签。补签时间以实际签发时间为准。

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
