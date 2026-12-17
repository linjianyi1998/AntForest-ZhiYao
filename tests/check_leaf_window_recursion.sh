#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/3] Checking ensureLeafWindow registers the window before showing it..."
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

echo "[2/3] Checking leaf window notifications from ourselves are ignored..."
grep -Fq 'if (sLeafWindow && note.object == sLeafWindow) return;' "$entry"

echo "[3/3] Checking changelog records the launch crash fix..."
grep -Fq '【修复启动闪退】' "$entry"

echo "All leaf window recursion checks passed successfully!"
