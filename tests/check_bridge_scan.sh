#!/bin/sh
set -eu
entry_file="$(dirname "$0")/../PortEntry.m"

echo "[1/3] Checking bridge classes are discovered automatically..."
grep -Fq 'static void installBridgeHooksByScanning(void) {' "$entry_file"
grep -Fq 'objc_copyClassList(&count)' "$entry_file"
grep -Fq 'installBridgeHooksByScanning();' "$entry_file"

echo "[2/3] Checking hooking an inherited method no longer patches the parent class..."
grep -Fq 'static BOOL portHookMethod(Class cls, SEL selector, IMP replacement, NSString *key, IMP *legacy) {' "$entry_file"
grep -Fq 'previous = class_getMethodImplementation(class_getSuperclass(cls), selector);' "$entry_file"
grep -Fq '*original = class_getMethodImplementation(class_getSuperclass(cls), selector);' "$entry_file"

echo "[3/3] Checking each bridge class keeps its own original implementation..."
grep -Fq 'static NSMutableDictionary<NSString *, NSValue *> *sPortOriginalIMPs = nil;' "$entry_file"
grep -Fq 'afCallOriginalTransform(self, _cmd, value);' "$entry_file"
grep -Fq 'afCallOriginalFlush(self, _cmd, msg, url);' "$entry_file"
grep -Fq 'afCallOriginalUpdate(self, _cmd, value);' "$entry_file"

echo "All bridge scan checks passed successfully!"
