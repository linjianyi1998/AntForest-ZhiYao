#!/bin/sh
set -eu

root="$(dirname "$0")/.."
entry="$root/PortEntry.m"

echo "[1/4] Checking switch sizing helpers exist..."
grep -Fq 'static CGSize afSwitchNativeSize(UISwitch *sw)' "$entry"
grep -Fq 'static void afFixSwitchAutoLayoutSize(UISwitch *sw)' "$entry"
grep -Fq 'w = MAX(w, 63);' "$entry"
grep -Fq 'h = MAX(h, 28);' "$entry"
grep -Fq 'static UIView *afScaledSwitchBox(UISwitch *sw, CGFloat scale)' "$entry"

echo "[2/4] Checking no Auto Layout switch is left without native size constraints..."
python - "$entry" <<'PY'
import re, sys
s = open(sys.argv[1], 'rb').read().decode('utf-8').replace('\r\n', '\n')
bad = []
for m in re.finditer(r'(?:UISwitch \*(\w+)|self\.(\w+)) = \[\[UISwitch alloc\] init\]', s):
    var = m.group(1) or ('self.' + m.group(2))
    seg = s[m.start():m.start() + 900]
    if var + '.translatesAutoresizingMaskIntoConstraints = NO;' in seg:
        bad.append(var)
assert not bad, 'UISwitch still uses raw Auto Layout without size helper: %r' % bad
print('all Auto Layout switches are sized')
PY

echo "[3/4] Checking the keep-alive cards use the sized switches..."
grep -Fq 'afFixSwitchAutoLayoutSize(sw);' "$entry"
grep -Fq '[sw.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16]' "$entry"

echo "[4/4] Checking the quick tile bar wraps the scaled switch..."
grep -Fq 'UIView *swBox = afScaledSwitchBox(sw, 0.62);' "$entry"
grep -Fq 'initWithArrangedSubviews:@[timeBtn, swBox]' "$entry"
grep -Fq 'initWithArrangedSubviews:@[icon, label, swBox]' "$entry"

echo "All switch overflow checks passed successfully!"
