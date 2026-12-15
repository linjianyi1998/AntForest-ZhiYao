#!/bin/sh
set -eu

source_file="$(dirname "$0")/../antforest/AntForestManager.m"

echo "[1/4] Checking stall close remembers the friend it was placed at..."
grep -Fq 'rentLastUser' "$source_file"
grep -Fq '@"friendUserId": rentLastUser' "$source_file"
grep -Fq 'sAntVillageReopenQueue' "$source_file"

echo "[2/4] Checking reopen queries the friend's village and opens on a free seat..."
grep -Fq 'com.alipay.antstall.user.shop.open' "$source_file"
grep -Fq 'friendSeatId' "$source_file"
grep -Fq 'canOpenShop' "$source_file"

echo "[3/4] Checking one-key open is only used as a fallback..."
grep -Fq '[strongSelf antVillageContinueReopenQueue];' "$source_file"
grep -Fq 'sAntVillageReopenQueue.count == 0 && sAntVillageReopenProbeFriendId.length == 0' "$source_file"
grep -Fq 'antVillageFinishReopenRoundIfNeeded' "$source_file"

echo "[4/4] Checking friend home responses are routed while reopening..."
grep -Fq 'sAntVillageReopenProbeFriendId.length > 0)) return YES;' "$source_file"
grep -Fq '[self antVillageHandleReopenFriendHome:seatsMap];' "$source_file"

echo "All Ant Village reopen checks passed successfully!"
