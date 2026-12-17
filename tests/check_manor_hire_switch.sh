#!/bin/sh
set -eu

header_file="$(dirname "$0")/../antforest/AntForestManager.h"
source_file="$(dirname "$0")/../antforest/AntForestManager.m"
entry_file="$(dirname "$0")/../PortEntry.m"

echo "[1/3] Checking the hire switch property and cancel API exist..."
grep -Fq '@property (assign, nonatomic) BOOL enableManorHire;' "$header_file"
grep -Fq 'cancelManorHireScan' "$header_file"

echo "[2/3] Checking every hire path respects the switch..."
grep -Fq 'if (!self.enableManorHire) { // 用户已关闭自动雇佣' "$source_file"
grep -Fq '[self cancelManorHireScan];' "$source_file"
grep -Fq '!self.enableManorHire || isManorRiskRestricted()' "$source_file"
grep -Fq 'sManorHireNeededCount > 0 && self.enableManorHire' "$source_file"
grep -Fq 'if (self.enableManorHire && isEating' "$source_file"
grep -Fq ': YES; // 可在“蚂蚁庄园设置”页关闭' "$entry_file"

echo "[3/3] Checking the manor settings panel is the only page exposing the switch..."
grep -Fq 'toggleHire:(UISwitch *)sender' "$entry_file"
grep -Fq 'forKey:@"enableManorHire"]' "$entry_file"
grep -Fq '自动雇佣好友小鸡' "$entry_file"
grep -Fq 'self.title = @"选择雇佣好友";' "$entry_file"
python - "$entry_file" <<'PY'
import sys
s = open(sys.argv[1], 'rb').read().decode('utf-8').replace('\r\n', '\n')
a = s.index('@implementation AntForestManorHirePanel')
b = s.index('\n@end', a)
cls = s[a:b]
assert 'UISwitch' not in cls, 'friend picker should not contain a switch anymore'
assert 'hireSwitch' not in s[:a], 'AntForestManorHirePanel interface still declares hireSwitch'
assert 'self.title = @\"蚂蚁庄园雇佣好友\";' not in s, 'old duplicated panel title still present'
assert 'showManorHire' not in s, 'old showManorHire entry still present'
assert 'addSubview:manorHire]' not in s, 'old duplicated root row still present'
assert s.count('[[AntForestManorHirePanel alloc] init]') == 1, 'friend picker should only be pushed from manor settings'
print('friend picker is switch-free and old duplicate entry removed')
PY

echo "All manor hire switch checks passed successfully!"
