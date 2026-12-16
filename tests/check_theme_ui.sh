#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/4] Checking theme helpers exist..."
grep -Fq 'static void afThemeApply(UIViewController *vc)' "$entry"
grep -Fq 'AFThemeBackgroundView' "$entry"
grep -Fq 'static void afGlassCard' "$entry"
grep -Fq 'static void afTintSwitches' "$entry"
grep -Fq 'static void afStyleSegmented' "$entry"

echo "[2/4] Checking main panel uses glass stats card, buttons and tiles..."
grep -Fq 'UIView *statsCard' "$entry"
grep -Fq 'afGlassCard(statsCard, 20);' "$entry"
grep -Fq 'afGlassCard(card, 24);' "$entry"
grep -Fq 'iconBg.backgroundColor' "$entry"
grep -Fq 'afTintSwitches(self.view);' "$entry"

echo "[3/4] Checking settings panel rows use glass cards with icon badges..."
grep -Fq 'afGlassCard(button, 18);' "$entry"
grep -Fq 'iconBadge.backgroundColor' "$entry"
grep -Fq 'afTintSwitches(contentView);' "$entry"

echo "[4/4] Checking panels call afThemeApply and changelog records the redesign..."
count=$(grep -Fc 'afThemeApply(self);' "$entry" || true)
if [ "${count:-0}" -lt 10 ]; then
    echo "FAIL: only ${count:-0} panels call afThemeApply" >&2
    exit 1
fi
grep -Fq '全新界面视觉升级' "$entry"

echo "All theme UI checks passed successfully!"
