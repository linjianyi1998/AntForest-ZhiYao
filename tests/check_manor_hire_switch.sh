#!/bin/sh
set -eu

header_file="$(dirname "$0")/../antforest/AntForestManager.h"
source_file="$(dirname "$0")/../antforest/AntForestManager.m"
entry_file="$(dirname "$0")/../PortEntry.m"

echo "[1/3] Checking the hire switch property and cancel API exist..."
grep -Fq 'enableManorHireFriend' "$header_file"
grep -Fq 'cancelManorHireScan' "$header_file"

echo "[2/3] Checking every hire path respects the switch..."
grep -Fq 'if (!self.enableManorHireFriend) {' "$source_file"
grep -Fq '[self cancelManorHireScan];' "$source_file"
grep -Fq '!self.enableAutoManor || !self.enableManorHireFriend || sManorHireNeededCount <= 0' "$source_file"
grep -Fq 'sManorHireNeededCount > 0 && self.enableManorHireFriend' "$source_file"
grep -Fq 'foodStock >= 50 && self.enableManorHireFriend) {' "$source_file"

echo "[3/3] Checking the hire panel exposes the switch and persists it..."
grep -Fq 'toggleManorHireFriend:' "$entry_file"
grep -Fq 'forKey:@"enableManorHireFriend"' "$entry_file"
grep -Fq '自动雇佣好友小鸡' "$entry_file"

echo "All manor hire switch checks passed successfully!"
