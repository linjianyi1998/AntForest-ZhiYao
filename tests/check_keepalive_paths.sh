#!/bin/sh
set -eu

entry_file="$(dirname "$0")/../PortEntry.m"
makefile="$(dirname "$0")/../Makefile"

echo "[1/6] Checking long-press on the leaf toggles keep-alive..."
grep -Fq 'UILongPressGestureRecognizer' "$entry_file"
grep -Fq 'antforestHandleLeafLongPress:' "$entry_file"
grep -Fq 'keepAliveApply(!sKeepAliveRequested, YES);' "$entry_file"
grep -Fq 'sLeafLongPressSuppressTapUntil' "$entry_file"

echo "[2/6] Checking keep-alive uses 3 embedded silent WAV segments with delegate replay and completion check..."
grep -Fq 'afWriteSilentWav' "$entry_file"
grep -Fq 'AntForestPort-keepalive-%ld.wav' "$entry_file"
grep -Fq '@[@1.2, @1.8, @1.5]' "$entry_file"
grep -Fq 'AFKeepAliveAudioDelegate' "$entry_file"
grep -Fq 'audioPlayerDidFinishPlaying' "$entry_file"
grep -Fq 'keepAlivePlayCurrentSegment' "$entry_file"
grep -Fq '播完检查' "$entry_file"
grep -Fq 'AVAudioSessionCategoryPlayback' "$entry_file"
grep -Fq 'AVAudioSessionCategoryOptionMixWithOthers' "$entry_file"
grep -Fq 'AVAudioSessionInterruptionNotification' "$entry_file"
grep -Fq 'AVAudioSessionMediaServicesWereResetNotification' "$entry_file"

echo "[3/6] Checking keep-alive state persists across launches..."
grep -Fq 'keepAliveBackgroundEnabled' "$entry_file"
grep -Fq 'keepAliveInstall();' "$entry_file"

echo "[4/6] Checking scheduled true-background shutdown and status self-check exist..."
grep -Fq 'trueBackgroundScheduledShutdownEnabled' "$entry_file"
grep -Fq 'trueBackgroundScheduledShutdownTime' "$entry_file"
grep -Fq 'keepAliveMonitorTick' "$entry_file"
grep -Fq 'keepAliveStatusReport' "$entry_file"
grep -Fq 'UIBackgroundModes' "$entry_file"
grep -Fq '后台存活判定' "$entry_file"
grep -Fq 'AFKeepAliveCenterPanel' "$entry_file"
grep -Fq 'keepAliveRunScheduledCheckNow' "$entry_file"

echo "[5/6] Checking leaf is an independent floating window with snap/hide gesture..."
grep -Fq '@interface AFLeafWindow : UIWindow' "$entry_file"
grep -Fq '@interface AFLeafHostController : UIViewController' "$entry_file"
grep -Fq 'ensureLeafWindow' "$entry_file"
grep -Fq 'antforestHandleLeafDoubleTap:' "$entry_file"
grep -Fq '绿叶已隐藏' "$entry_file"
grep -Fq 'windowLevel = UIWindowLevelAlert + 5' "$entry_file"

echo "[6/6] Checking the build links AVFoundation..."
grep -Fq -- '-framework AVFoundation' "$makefile"

echo "All keep-alive checks passed successfully!"
