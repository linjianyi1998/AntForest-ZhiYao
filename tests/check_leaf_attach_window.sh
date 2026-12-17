#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/4] Checking the leaf no longer creates an independent UIWindow..."
if grep -Fq 'AFLeafWindow' "$entry" || grep -Fq 'ensureLeafWindow' "$entry" || grep -Fq 'initWithWindowScene:scene' "$entry"; then
    echo "FAIL: independent leaf window code still present" >&2
    exit 1
fi

echo "[2/4] Checking the leaf attaches to the app's own window like upstream..."
grep -Fq 'static UIWindow *leafTargetWindow(void)' "$entry"
grep -Fq 'UIWindow *window = controller.view.window;' "$entry"
grep -Fq 'UIView *parentView = window ?: controller.view;' "$entry"
grep -Fq 'static UIButton *createLeafButtonInView(UIView *parentView, BOOL reveal)' "$entry"
grep -Fq '[parentView addSubview:button];' "$entry"
grep -Fq 'attachLeafTapGestures(button, parentView);' "$entry"
grep -Fq 'attachLeafTapGestures(keep, targetWindow);' "$entry"

echo "[3/4] Checking the existing interactions are preserved..."
grep -Fq 'attachLeafLongPress(button, parentView);' "$entry"
grep -Fq 'handleLeafDoubleTap' "$entry"
grep -Fq 'keepAliveApply(!sKeepAliveRequested, YES);' "$entry"

echo "[4/4] Checking changelog records the switch back to the main window..."
grep -Fq '【悬浮绿叶恢复显示】' "$entry"

echo "All leaf window checks passed successfully!"
