#!/bin/zsh
# 發布用。會自動產生版本號、寫進 index.html、commit 並 push。
# 用法：./release.sh "這次改了什麼"
#
# 版本號格式：v年.月.日.當日第幾次發布  例如 v2026.09.01.2
# 日期一看就知道新舊，同一天多次發布會自動遞增。不要手動改 index.html 裡的版本號。

set -e
cd "$(dirname "$0")"

if [ -z "$1" ]; then
  echo "用法：./release.sh \"commit 訊息\""
  exit 1
fi

if [ -n "$(git status --porcelain --untracked-files=no | grep -v '^?? ' || true)" ] || [ -n "$(git status --porcelain)" ]; then
  : # 有改動才需要發布，正常情況
else
  echo "沒有任何改動，不需要發布。"
  exit 1
fi

TODAY=$(date +%Y-%m-%d)
N=$(( $(git log --since="$TODAY 00:00:00" --oneline 2>/dev/null | wc -l | tr -d ' ') + 1 ))
V="v$(date +%Y.%m.%d).$N"

python3 - "$V" <<'PY'
import sys, re, io
v = sys.argv[1]
p = 'index.html'
s = io.open(p, encoding='utf-8').read()
new, n = re.subn(r"^const APP_VERSION = '[^']*'; // @VERSION@",
                 "const APP_VERSION = '%s'; // @VERSION@" % v,
                 s, count=1, flags=re.M)
if n != 1:
    sys.exit('中止：index.html 裡找不到唯一的 @VERSION@ 標記')
io.open(p, 'w', encoding='utf-8').write(new)
print('版本號已寫入：' + v)
PY

grep -q "const APP_VERSION = '$V';" index.html || { echo "中止：版本號寫入後讀回失敗"; exit 1; }

git add -A
git commit -q -m "$1

版本 $V"
git push -q

echo "已推送 $V（commit $(git log -1 --format=%h)）"
echo "約 1 分鐘後生效：https://matsuyuansong-arch.github.io/photo2pdf/"
