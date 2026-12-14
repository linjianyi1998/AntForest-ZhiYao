#!/bin/sh
set -eu

port_file="$(dirname "$0")/../PortEntry.m"

echo "[1/3] Checking auto-collect (friend energy) defaults to OFF..."
grep -Fq 'manager.enableAutoCollect = [defaults objectForKey:@"enableAutoCollect"] ? [defaults boolForKey:@"enableAutoCollect"] : NO;' "$port_file"

echo "[2/3] Checking background loop defaults to OFF..."
grep -Fq 'manager.enableBackgroundLoop = [defaults objectForKey:@"enableBackgroundLoop"] ? [defaults boolForKey:@"enableBackgroundLoop"] : NO;' "$port_file"
if grep -Fq 'forKey:@"enableBackgroundLoop"] : YES;' "$port_file"; then
    echo "FAIL: background loop still defaults to YES"
    exit 1
fi

echo "[3/3] Checking one-time migration resets legacy stored ON values..."
grep -Fq 'defaultsOffMigrated_v331' "$port_file"
grep -Fq '[defaults setBool:NO forKey:@"enableAutoCollect"];' "$port_file"
grep -Fq '[defaults setBool:NO forKey:@"enableBackgroundLoop"];' "$port_file"

echo "All defaults-off checks passed successfully!"
