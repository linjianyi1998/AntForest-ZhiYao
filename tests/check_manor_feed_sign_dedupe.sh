#!/bin/sh
set -eu
root="$(dirname "$0")/.."
src="$root/antforest/AntForestManager.m"
entry="$root/PortEntry.m"

echo "[1/3] Checking manor feed refuses to send 180g when stock is below 180g..."
grep -Fq 'knownFoodStock > 0 && knownFoodStock < 180' "$src"
grep -Fq '饲料存量不足 180g（当前 %ldg），暂不投喂' "$src"
if grep -Fq '背包存量不足 180g（当前 %ldg），尝试投喂' "$src"; then
    echo "FAIL: old insufficient-feed attempt still present" >&2
    exit 1
fi

echo "[2/3] Checking daily sign is deduplicated..."
grep -Fq 'sLastSignSendAtByKey' "$src"
grep -Fq '跳过重复签到请求' "$src"
grep -Fq 'signAlreadyDone' "$src"
grep -Fq 'dupSignIndexes' "$src"

echo "[3/3] Checking changelog records these fixes..."
grep -Fq '修复重复签到与无效投喂' "$entry"

echo "All feed/sign dedupe checks passed successfully!"
