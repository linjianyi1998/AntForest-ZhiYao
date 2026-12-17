#!/bin/sh
set -eu

root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/4] Checking only one UI writer per duplicated-prone feature..."
test "$(grep -c 'forKey:@"enableAutoRevive"]' "$entry")" -eq 1
test "$(grep -c 'forKey:@"enableManorHire"]' "$entry")" -eq 1
python - "$entry" <<'PY'
import sys
s = open(sys.argv[1], 'rb').read().decode('utf-8').replace('\r\n', '\n')
for key, cls in [('enableAutoRevive', 'AntForestReviveSettingsPanel'), ('enableManorHire', 'AntForestManorSettingsPanel')]:
    idx = s.index('forKey:@"%s"]' % key)
    a = s.index('@implementation ' + cls)
    b = s.index('\n@end', a)
    assert a <= idx <= b, '%s written outside %s' % (key, cls)
a = s.index('@implementation AntForestSettingsPanel')
b = s.index('\n@end', a)
root_cls = s[a:b]
assert 'UIButton *revive =' not in root_cls and 'reviveSwitch' not in root_cls, 'old revive row still in settings'
assert 'toggleAutoRevive' not in root_cls, 'old root revive toggle still present'
assert 'showManorHire' not in s, 'old duplicated manor entry still present'
assert root_cls.count('[contentView addSubview:reviveSettingsRow]') == 1
assert root_cls.count('[contentView addSubview:manorSettingsRow]') == 1
print('single entry per feature ok')
PY

echo "[2/4] Checking log panel expanded switches are properties synced with quick tiles..."
grep -Fq '@property (nonatomic, strong) UISwitch *autoSwitch;' "$entry"
grep -Fq '@property (nonatomic, strong) UISwitch *selfSwitch;' "$entry"
grep -Fq '@property (nonatomic, strong) UISwitch *rainSwitch;' "$entry"
grep -Fq '@property (nonatomic, strong) UISwitch *loopSwitch;' "$entry"
grep -Fq 'if (self.autoSwitch) self.autoSwitch.on = mgr.enableAutoCollect;' "$entry"
grep -Fq 'if (self.selfSwitch) self.selfSwitch.on = mgr.enableSelfCollect;' "$entry"
grep -Fq 'if (self.rainSwitch) self.rainSwitch.on = mgr.enableAutoRain;' "$entry"
grep -Fq 'if (self.loopSwitch) self.loopSwitch.on = mgr.enableBackgroundLoop;' "$entry"
grep -Fq '[self applyQuickSwitchIndex:0 on:sender.on];' "$entry"
grep -Fq '[self applyQuickSwitchIndex:3 on:sender.on];' "$entry"

echo "[3/4] Checking settings-page scheduled shutdown changes notify the main panel..."
grep -Fq 'postNotificationName:@"AFQuickSwitchStateChanged"' "$entry"
grep -Fq 'addObserver:self selector:@selector(onQuickStateChanged) name:@"AFQuickSwitchStateChanged"' "$entry"

echo "[4/4] Checking changelog records this round..."
grep -Fq '【合并自动复活重复入口】' "$entry"
grep -Fq '【主面板开关状态同步】' "$entry"
grep -Fq '【定时关闭状态同步】' "$entry"

echo "All duplicate-entry checks passed successfully!"
