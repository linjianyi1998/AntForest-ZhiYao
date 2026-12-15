#!/bin/sh
set -eu

entry_file="$(dirname "$0")/../PortEntry.m"
makefile="$(dirname "$0")/../Makefile"

echo "[1/4] Checking long-press on the leaf toggles keep-alive..."
grep -Fq 'UILongPressGestureRecognizer' "$entry_file"
grep -Fq 'antforestHandleLeafLongPress:' "$entry_file"
grep -Fq 'keepAliveApply(!sKeepAliveRequested, YES);' "$entry_file"
grep -Fq 'sLeafLongPressSuppressTapUntil' "$entry_file"

echo "[2/4] Checking keep-alive uses a looping silent audio session..."
grep -Fq 'AVAudioSessionCategoryPlayback' "$entry_file"
grep -Fq 'AVAudioSessionCategoryOptionMixWithOthers' "$entry_file"
grep -Fq 'blank_caf' "$entry_file"
grep -Fq 'numberOfLoops = -1' "$entry_file"

echo "[3/4] Checking keep-alive state persists across launches..."
grep -Fq 'keepAliveBackgroundEnabled' "$entry_file"
grep -Fq 'keepAliveInstall();' "$entry_file"

echo "[4/4] Checking the build links AVFoundation..."
grep -Fq -- '-framework AVFoundation' "$makefile"

echo "All keep-alive checks passed successfully!"
