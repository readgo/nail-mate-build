# nail-mate-build

> GitHub Actions 自动构建 NailMate 美甲机 Android 客户端

本仓库**不含源代码**，仅用于 CI/CD 持续集成。源码托管在 Gitee 私有仓库，由 Actions 拉取后编译出 debug APK 并发布到 GitHub Release。

## 构建产物

| 产物 | 命名 |
|------|------|
| Debug APK | `NailMate-<版本>-<构建时间>.apk`（北京时间为准） |

## 触发构建

```bash
bash scripts/publish.sh           # VERSION patch+1，commit + tag + push（一次完成）
bash scripts/publish.sh --dry-run # 只打印将做什么
```

- 触发源是 **main 分支**：GitHub Actions 缓存跨 tag 不共享，tag 只作版本标记与 Release 名。
- 也可在 GitHub 页面 → Actions → Build NailMate APK → Run workflow 手动触发（仅验证构建，不出 Release）。

## 缓存

Gradle 依赖与 wrapper 走 `actions/cache`（restore/save 分离，key `gradle-<os>-v1`），已命中不重复保存。依赖大升级时手动把 workflow 里 key 的 `v1` bump 到 `v2`。

## GitHub Secrets（必须配置）

| Secret | 说明 |
|--------|------|
| `SOURCE_USERNAME` | Gitee 用户名 |
| `SOURCE_TOKEN`    | Gitee 私人令牌（仅需源码仓库读权限） |
| `SOURCE_REPO`     | 源码仓库（`owner/name`） |
| `SOURCE_BRANCH`   | 拉取的分支名 |

配置方式：

```bash
gh secret set SOURCE_USERNAME -R readgo/nail-mate-build --body "<Gitee 用户名>"
gh secret set SOURCE_TOKEN    -R readgo/nail-mate-build --body "<Gitee 私人令牌>"
gh secret set SOURCE_REPO     -R readgo/nail-mate-build --body "jing1984/nail-mate-app"
gh secret set SOURCE_BRANCH   -R readgo/nail-mate-build --body "master"
```

## 工作原理

```
publish.sh 发版 → main push → GitHub Actions
    ├─ actions/cache 恢复 Gradle 缓存
    ├─ git clone Gitee 源码（凭证走 Secrets，日志自动掩码）
    ├─ JDK 17 + ./gradlew assembleDebug
    ├─ 未命中缓存时保存缓存
    └─ NailMate-<版本>-<时间>.apk 发布到 GitHub Release v<版本>
```

本仓库不保存任何密钥与源码；签名使用 debug 签名（正式签名待接入时再增加 keystore Secrets）。
