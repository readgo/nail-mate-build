#!/bin/bash
#===============================================
# nail-mate-build - 统一发布脚本（唯一入口）
#
# 一次发布 = 一个版本提交 + 一个版本 tag + 一次 push：
#   1. 读 VERSION，patch +1
#   2. 写回 VERSION，commit "release: vX.Y.Z"
#   3. 打 tag vX.Y.Z
#   4. git push origin main vX  ← 只推一次
#
# 触发源是 main 而不是 tag：GitHub Actions 缓存跨 tag 不共享，
# 只有当前分支/默认分支可见。tag 在这里只作版本标记与 Release 名。
#
# 用法：
#   bash scripts/publish.sh           # 正常发版（VERSION +1）
#   bash scripts/publish.sh --dry-run # 只打印将做什么
#===============================================
set -euo pipefail
cd "$(dirname "$0")/.."

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

REMOTE="${REMOTE:-origin}"
BRANCH="main"

VERSION="$(tr -d '[:space:]' < VERSION)"
MAJOR="${VERSION%%.*}"
REST="${VERSION#*.}"
MINOR="${REST%%.*}"
PATCH="${REST#*.}"
NEW_VERSION="$MAJOR.$MINOR.$((PATCH + 1))"

if [ "$DRY_RUN" = "1" ]; then
    echo "[dry-run] VERSION: $VERSION -> $NEW_VERSION"
    echo "[dry-run] 将执行: commit 'release: v$NEW_VERSION' + tag v$NEW_VERSION + push main 和 tag"
    exit 0
fi

[ -n "$(git status --porcelain VERSION 2>/dev/null || true)" ] && git add VERSION
echo "$NEW_VERSION" > VERSION
git add VERSION
git commit -m "release: v$NEW_VERSION"
git tag "v$NEW_VERSION"
git push "$REMOTE" "refs/heads/$BRANCH:refs/heads/$BRANCH" "refs/tags/v$NEW_VERSION"
echo "已发布 v$NEW_VERSION，GitHub Actions 构建中：https://github.com/$(git -C . remote get-url "$REMOTE" | sed -E 's#.*github.com[:/]##; s#\.git$##')/actions"
