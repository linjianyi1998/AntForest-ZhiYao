#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/4] Checking every settings switch is attached to its row..."
python - "$entry" <<'PY'
import re, sys
s = open(sys.argv[1], 'rb').read().decode('utf-8').replace('\r\n', '\n')
a = s.index('@implementation AntForestSettingsPanel')
b = s.index('\n@end', a)
cls = s[a:b]
missing = [sw for sw in re.findall(r'UISwitch \*(\w+) = \[\[UISwitch alloc\] init\]', cls) if ('addSubview:' + sw) not in cls]
assert not missing, 'switches not attached: %r' % missing
print('all switches attached')
PY

echo "[2/4] Checking settings scroll view is pinned with Auto Layout and rows have heights..."
grep -Fq '[scrollView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor]' "$entry"
grep -Fq '[scrollView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor]' "$entry"
for row in dailyTaskRow nightRow shutdownRow manorSettingsRow reviveSettingsRow keepAliveRow helpRow manualRow exportRiskRow clearCacheRow logLimitRow; do
    grep -Fq "[$row.heightAnchor constraintEqualToConstant:70]" "$entry" || { echo "FAIL: missing height for $row" >&2; exit 1; }
done

echo "[3/4] Checking the log panel has only one quick-switch bar..."
if grep -Fq 'bottomBar' "$entry" || grep -Fq 'buildBottomQuickBar' "$entry"; then
    echo "FAIL: bottom quick bar still present" >&2
    exit 1
fi
grep -Fq 'buildQuickSwitchBar' "$entry"
grep -Fq '[self.tableView.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-4]' "$entry"

echo "[4/4] Checking changelog records these fixes..."
grep -Fq '【修复设置页空白】' "$entry"
grep -Fq '【去掉重复的底部快捷开关】' "$entry"

echo "All settings visibility checks passed successfully!"
