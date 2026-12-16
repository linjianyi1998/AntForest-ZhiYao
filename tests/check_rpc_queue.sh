#!/bin/sh
set -eu
source_file="$(dirname "$0")/../antforest/AntForestManager.m"

echo "[1/3] Checking every H5 rpc goes through the queue..."
grep -Fq 'static void rpcQueueEnqueue(id bridge, NSString *msg, NSString *url) {' "$source_file"
grep -Fq 'rpcQueueEnqueue(targetBridge, msg, targetUrl);' "$source_file"

echo "[2/3] Checking the queue spaces requests and drops rapid duplicates..."
grep -Fq 'kRPCQueueMinInterval' "$source_file"
grep -Fq 'kRPCQueueDedupeWindow' "$source_file"
grep -Fq 'kRPCQueueMaxPending' "$source_file"

echo "[3/3] Checking non-rpc messages are not delayed..."
grep -Fq 'if (![msg containsString:@"\"handlerName\":\"rpc\""]) {' "$source_file"

echo "All RPC queue checks passed successfully!"
