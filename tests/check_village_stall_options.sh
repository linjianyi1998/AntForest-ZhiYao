#!/bin/sh
set -eu
root="$(dirname "$0")/.."
header="$root/antforest/AntForestManager.h"
source="$root/antforest/AntForestManager.m"
entry="$root/PortEntry.m"

echo "[1/5] Checking the two new village properties exist..."
grep -Fq '@property (nonatomic, assign) NSInteger antVillageStallHours;' "$header"
grep -Fq '@property (nonatomic, assign) BOOL enableAntVillageKickTimeout;' "$header"

echo "[2/5] Checking stall close uses the 2-6 hour configurable threshold..."
grep -Fq 'long long stallThresholdMs = (long long)stallHours * 3600LL * 1000LL;' "$source"
grep -Fq 'nowMs - gmtLastRent >= stallThresholdMs' "$source"
grep -Fq 'if (stallHours < 2 || stallHours > 6) stallHours = 6;' "$source"
if grep -Fq '360LL * 60LL * 1000LL' "$source"; then
    echo "FAIL: old fixed 6h threshold still present" >&2
    exit 1
fi

echo "[3/5] Checking the timeout-friend sendback switch..."
grep -Fq 'if (self.enableAntVillageKickTimeout && now - sAntVillageLastSendBackAt > 20.0) {' "$source"
grep -Fq 'action:@selector(toggleAntVillageKickTimeout:)' "$entry"
grep -Fq 'forKey:@"enableAntVillageKickTimeout"]' "$entry"
grep -Fq 'enableAntVillageKickTimeout = [defaults objectForKey:@"enableAntVillageKickTimeout"]' "$entry"

echo "[4/5] Checking the settings picker offers 2-6 hours..."
grep -Fq 'action:@selector(showVillageStallHoursPicker)' "$entry"
grep -Fq 'for (NSInteger hours = 2; hours <= 6; hours++) {' "$entry"
grep -Fq 'forKey:@"antVillageStallHours"]' "$entry"
grep -Fq 'if (villageStallHours < 2 || villageStallHours > 6) villageStallHours = 6;' "$entry"

echo "[5/5] Checking leaf panel opens at medium detent by default..."
grep -Fq 'panel.sheetPresentationController.selectedDetentIdentifier = UISheetPresentationControllerDetentIdentifierMedium;' "$entry"
if grep -Fq 'maximumDetentValue * 0.88' "$entry"; then
    echo "FAIL: old near-fullscreen custom detent still present" >&2
    exit 1
fi

echo "All Ant Village stall option checks passed successfully!"
