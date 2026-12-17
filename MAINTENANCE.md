# 维护与验收

## 1. 初始状态

2026-12-17 检查时，工作目录没有可用的 Git 元数据，在 fork 子目录单独克隆。RanEigen/flake-templates 与 the-nix-way/dev-templates 的 main 同为 e3092a0。没有发现个人独有提交或待恢复的改动。保持 upstream 只读。仓库最初没有 main 保护、Auto-merge 或同步密钥。

## 2. 新项目和输入

根 flake.nix 和所有 45 个模板改用间接输入 nixpkgs。根 flake.lock 固定 GitHub 修订及哈希，删除重复包集。Rust 的 Fenix 共享同一个 nixpkgs。更新根 Fenix 后同步修改 rust/flake.nix 的修订，运行 python3 scripts/check.py 核对。

Nix 2.36.1 实测系统 Registry 指向 store 路径，系统 flake.lock 的根输入指向 nixpkgs_3，实际来源为南大 nixpkgs-unstable 通道 tarball。没有发现 Git URL 重写。二进制缓存独立于源码。不要直接复制整个系统锁。

在空目录执行下列命令。首次部署前可将 GitHub 引用换成本地克隆的绝对路径加 #dvt。

```bash
nix run github:RanEigen/flake-templates#dvt -- go
jq '.nodes[.nodes[.root].inputs.nixpkgs].locked' flake.lock
git init
git add flake.nix flake.lock
nix develop --no-update-lock-file
```

scripts/dvt.sh 默认从 $HOME/nixos-config 读取锁，可通过 DVT_INPUTS_FROM 指定其他已锁定的本地 flake 目录。找不到默认系统锁时使用仓库根锁。脚本先初始化，再用 --inputs-from 将结果写到临时文件，核对包集并拒绝本地路径，最后以禁止覆盖模式写出独立锁。已有 flake.nix 或 flake.lock 时退出。锁定失败时已初始化的文件仍在，修复来源后在新目录重试。已有项目不随系统或模板更新。

南大通道 URL 会滚动，哈希保证内容一致，无法保证旧归档一直可下载。需要长期在干净机器上复现时，可将 DVT_INPUTS_FROM 设为此仓库的本地克隆目录，使用固定 GitHub 提交。不要为了解决哈希错误直接删除旧项目的锁。

## 3. 模板审查

| 模板 | 相对上游的变化及原因 |
| --- | --- |
| c-cpp、c、cpp | CXXFLAGS 默认 -std=c++23，供 CMake 等读取。直接调用编译器需传入选项。gtest 归入 buildInputs。Darwin 不安装 GDB。 |
| haskell | 默认保留 GHC、Cabal、HLS。另用 nix develop .#shake 加入 Shake 工具。项目库依赖仍应写入 Cabal。 |
| rust | 保留 Fenix stable、Clippy、rustfmt、源码、分析器及 Cargo 扩展。OpenSSL 归入 buildInputs，pkg-config 留作构建工具。 |
| go | 移除强制 1.27 的 overlay，使用包集默认 Go、gotools 和 golangci-lint。 |
| python | 保留 3.13、venvShellHook、pip 和版本提醒。已有 .venv 需手动迁移。 |
| latex | 默认 Tectonic 和 TexLab。Tectonic 首次编译可能需联网。完整 TeX Live 通过 nix develop .#full 获取。 |
| typst | 保留 typst、typstyle、tinymist。 |
| nix | 保留 nixd、nixfmt、statix 等上游工具。 |
| shell | ShellCheck 外增加 shfmt。 |
| 其余模板及 default | 仅统一输入，保留原有目录、别名和工具。原先使用稳定包集的模板也会跟随所选锁。 |

## 4. 同步与 CI

.github/workflows/sync.yml 每周一 03:17 UTC 或手动从 main 运行。scripts/merge.sh 从已有 bot/sync-upstream 或 origin/main 开始，先合入个人 main，再以 --no-ff 合入 upstream/main。无更新或无文件差异时跳过。冲突、自动化脚本变化和非快进推送都停止。已有同步 PR 复用，CI 超时或失败后修复并重跑同步。

.github/workflows/ci.yml 只读，不保留 checkout 凭据。三个平台求值，Linux 构建格式检查、C++23 语法测试和 Shell 环境。其余大环境只强制求值 drvPath。scripts/check.py 核对注册、配置、初始化文件和锁图。新增定制时同步增加回归断言。静态断言不能证明所有未来改动的语义等价。

## 5. 验收命令

```bash
bash scripts/test-sync.sh
python3 scripts/check.py
nix flake show --no-update-lock-file
nix flake check --all-systems --no-build --no-update-lock-file
nix flake check --no-update-lock-file
```

临时 Git 仓库覆盖无更新、双亲合并、同文件分区修改、人工提交保留和冲突停止。模拟 gh 验证失败不请求合并，成功只对指定 SHA 请求 --auto --merge。真实自动合并需配置凭据并等待下一次上游变化。初次本机验收已验证 48 个入口、三平台模板求值、格式、Shell 和 C++ 检查，以及本机 Go 和 Rust 独立锁。未在 ARM 硬件上构建大型环境。

## 6. GitHub 设置与故障恢复

main 保护要求 PR、0 个必需批准、严格跟上基线、GitHub Actions 的 template-ci 成功。管理员也受限，禁止强推和删除。仓库开启 Merge commits、Auto-merge 和 Issues。scripts/gate.sh 最多等 40 分钟，校验 PR、工作流结论、必需检查和 HEAD。GitHub 在所有条件已满足时可能立即合并。

在 Settings → Environments → upstream-sync 中仅允许 main 部署。任选一种凭据，不要将密钥写入仓库或普通 PR 工作流。

- 优先安装仅授权此仓库的 GitHub App，设置环境变量 SYNC_CLIENT_ID 和环境密钥 SYNC_PRIVATE_KEY。
- 备用方案为仅此仓库的 Fine-grained PAT，存入环境密钥 UPSTREAM_SYNC_TOKEN，留空 SYNC_CLIENT_ID。设置有效期并定期轮换。
- 两种方案均需 Contents 和 Pull requests 读写，Actions 和 Checks 只读，报告 Issue 时需 Issues 读写。无需管理权限、工作流写权限或绕过保护。默认 GITHUB_TOKEN 只读，不用于创建同步 PR。

冲突时查看 Actions 日志和 PR 评论或 Issue。在干净的新克隆中执行下列操作。每次 merge 遇到冲突都先手动检查差异，逐文件 git add 并 git merge --continue，再执行下一步。

```bash
git remote add upstream https://github.com/the-nix-way/dev-templates.git
git remote set-url --push upstream DISABLED
git fetch origin
git fetch upstream main
# 远端已有同步分支时
git switch --track origin/bot/sync-upstream
# 仅当远端尚无该分支时改用 git switch -c bot/sync-upstream origin/main
git merge --no-ff --no-edit origin/main
git merge --no-ff --no-edit upstream/main
bash scripts/test-sync.sh
python3 scripts/check.py
nix flake check --no-update-lock-file
git push origin HEAD:refs/heads/bot/sync-upstream
```

从 main 手动重新运行 Sync upstream。若涉及 .github 或 scripts，请人工审查并通过普通 PR 合并，仍需通过保护检查。根锁冲突时核对个人输入图及上游变更，保留单一包集，不要整文件选择任一方。
