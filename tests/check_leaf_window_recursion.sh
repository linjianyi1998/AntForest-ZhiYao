#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/4] Checking ensureLeafWindow registers the window before showing it..."
python - "$entry" <<'PY'
import sys
s = open(sys.argv[1], 'rb').read().decode('utf-8').replace('\r\n', '\n')
a = s.index('static UIWindow *ensureLeafWindow(void) {')
b = s.index('\n}\n', a) + 3
body = s[a:b]
assert 'static BOOL sCreatingLeafWindow = NO;' in body, 'missing reentrancy guard'
assert 'if (sCreatingLeafWindow) return nil;' in body, 'missing reentrancy check'
i_set = body.index('sLeafWindow = win;')
i_show = body.index('win.hidden = NO;')
assert i_set < i_show, 'sLeafWindow must be assigned before win.hidden = NO'
print('ensureLeafWindow order ok')
PY

echo "[2/4] Checking leaf window notifications from ourselves are ignored..."
grep -Fq 'if (sLeafWindow && note.object == sLeafWindow) return;' "$entry"

echo "[3/4] Checking leaf window waits for a real UIWindowScene instead of creating an orphan window..."
grep -Fq 'if (!scene) return nil;' "$entry"
grep -Fq 'sLeafWindow.windowScene == nil' "$entry"
grep -Fq 'initWithWindowScene:scene' "$entry"
if grep -Fq 'AFLeafWindow alloc] initWithFrame:' "$entry"; then
    echo "FAIL: orphan-window fallback still present" >&2
    exit 1
fi
grep -Fq 'static const double delays[] = {0.3, 0.8, 1.5, 2.5, 4.0, 6.0, 9.0};' "$entry"

echo "[4/4] Checking changelog records the fixes..."
grep -Fq '【修复启动闪退】' "$entry"
grep -Fq '【修复悬浮绿叶不显示】' "$entry"

echo "All leaf window recursion checks passed successfully!"
