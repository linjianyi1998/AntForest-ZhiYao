#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/3] Checking the love tree row hides its chevron..."
grep -Fq 'action:@selector(showLoveTreeOptions) showChevron:NO];' "$entry"
grep -Fq 'showChevron:(BOOL)showChevron' "$entry"
grep -Fq 'chevron = (showChevron && action)' "$entry"

echo "[2/3] Checking the log panel refuses duplicate presentation..."
grep -Fq 'static __weak AntForestLogPanel *sActiveLogPanel = nil;' "$entry"
grep -Fq 'if ([vc isKindOfClass:[AntForestLogPanel class]]) return;' "$entry"

echo "[3/3] Checking the changelog records these two fixes..."
grep -Fq '【设置页：真爱树卡片去掉多余箭头】' "$entry"
grep -Fq '【修复日志面板按钮重影】' "$entry"

echo "All UI polish checks passed successfully!"
