#!/bin/sh
set -eu

root="$(dirname "$0")/.."
source_file="$root/antforest/AntForestManager.m"
entry_file="$root/PortEntry.m"

echo "[1/5] Checking H5 visit helpers exist..."
grep -Fq 'static NSString *afCleanTaskJumpUrl(NSString *jumpUrl)' "$source_file"
grep -Fq 'static BOOL afIsManualOnlyRewardTask(NSString *title, NSString *taskType, NSString *jumpUrl)' "$source_file"
grep -Fq 'static BOOL afLooksLikeH5VisitRewardTask(NSString *title, NSString *jumpUrl, NSString *btnText)' "$source_file"

echo "[2/5] Checking hidden WKWebView loads all task H5 links with AlipayJSBridge shim + relay..."
grep -Fq 'afSilentBridge' "$source_file"
grep -Fq 'afSilentTaskBridgeShimJS' "$source_file"
grep -Fq 'afRelaySilentTaskWebMessage' "$source_file"
grep -Fq 'sSilentTaskBridgeHandler = [[AFSilentTaskBridgeHandler alloc] init];' "$source_file"
grep -Fq 'AFSilentTaskBridgeHandler : NSObject <WKScriptMessageHandler>' "$source_file"
if grep -Fq 'BOOL isTaobaoOrDaoliu = [cleanUrl containsString:@"taobao.com"]' "$source_file"; then
    echo "FAIL: hidden webview still restricted to taobao/daoliu only" >&2
    exit 1
fi

echo "[3/5] Checking default 8s dwell for browse-like H5 tasks and retry-safe H5 errors..."
grep -Fq 'explicitBrowseSec = 8;' "$source_file"
grep -Fq 'gCurrentExecutingTaskIsH5Visit' "$source_file"
grep -Fq 'gCurrentExecutingTaskIsH5Visit && ![opType containsString:@"receiveTaskAward"]' "$source_file"

echo "[4/5] Checking manual-only filter and breakdown summary log..."
grep -Fq 'afIsManualOnlyRewardTask(taskTitle, taskType, jumpUrl)' "$source_file"
grep -Fq 'sceneManualTitles' "$source_file"
grep -Fq 'sceneRiskTitles' "$source_file"
grep -Fq '本轮任务调度结束（已完成 %ld/%ld 项）' "$source_file"
grep -Fq '项需外部 App 或游戏内操作' "$source_file"

echo "[5/5] Checking changelog records this round..."
grep -Fq '【H5 浏览任务真实加载】' "$entry_file"
grep -Fq '【外部 App 与游戏关卡任务归类】' "$entry_file"
grep -Fq '【跳过原因分项日志】' "$entry_file"

echo "All reward browse automation checks passed successfully!"
