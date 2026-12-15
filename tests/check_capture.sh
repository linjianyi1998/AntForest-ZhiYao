#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry_file="$root/PortEntry.m"

echo "[1/3] Checking the capture switch and its records panel..."
grep -Fq '@interface AFRPCCapturePanel : UITableViewController' "$entry_file"
grep -Fq -- '- (void)toggleRPCCapture:(UISwitch *)sender {' "$entry_file"
grep -Fq 'forKey:kRPCCaptureDefaultsKey' "$entry_file"
grep -Fq 'static const NSUInteger kRPCCaptureMaxRecords = 600;' "$entry_file"

echo "[2/3] Checking outgoing requests and responses are both recorded..."
grep -Fq 'afCaptureAdd(@"发", gLastRpcOperationType, afCapturePayload(msgStr));' "$entry_file"
grep -Fq 'if (sRPCCaptureEnabled) afCaptureResponse(value);' "$entry_file"

echo "[3/3] Checking the switch is reachable from settings..."
grep -Fq '@selector(showRPCCapture)' "$entry_file"
grep -Fq 'settingsButtonWithTitle:@"抓包（记录 H5 请求）"' "$entry_file"

echo "All capture checks passed successfully!"
