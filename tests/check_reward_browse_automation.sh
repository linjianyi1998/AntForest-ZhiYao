#!/bin/sh
set -eu

root="$(dirname "$0")/.."
source_file="$root/antforest/AntForestManager.m"
entry_file="$root/PortEntry.m"
readme_file="$root/README.md"

echo "[1/6] Checking reward/treasure task pipeline follows upstream v3.3.2 (no speculative skips)..."
if grep -Fq 'afIsManualOnlyRewardTask' "$source_file"; then echo "FAIL: manual-only skip filter should be removed" >&2; exit 1; fi
if grep -Fq 'afLooksLikeH5VisitRewardTask' "$source_file"; then echo "FAIL: 8s heuristic dwell should be removed" >&2; exit 1; fi
if grep -Fq 'gCurrentExecutingTaskIsH5Visit' "$source_file"; then echo "FAIL: H5 visit flag should be removed" >&2; exit 1; fi
if grep -Fq 'explicitBrowseSec = 8;' "$source_file"; then echo "FAIL: 8s dwell should be removed" >&2; exit 1; fi
if grep -Fq 'afSilentTaskBridgeShimJS' "$source_file"; then echo "FAIL: AlipayJSBridge shim should be removed" >&2; exit 1; fi
if grep -Fq 'AFSilentTaskBridgeHandler' "$source_file"; then echo "FAIL: silent web message handler should be removed" >&2; exit 1; fi
if grep -Fq 'afRelaySilentTaskWebMessage' "$source_file"; then echo "FAIL: silent web relay should be removed" >&2; exit 1; fi

echo "[2/6] Checking upstream silentlyPrefetchTaskUrl is restored (taobao/daoliu hidden webview only)..."
grep -Fq 'static void silentlyPrefetchTaskUrl(NSString *jumpUrl)' "$source_file"
grep -Fq 'BOOL isTaobaoOrDaoliu = [cleanUrl containsString:@"taobao.com"] || [cleanUrl containsString:@"starlink"] || [cleanUrl containsString:@"tmall.com"] || [cleanUrl containsString:@"goofish.com"]' "$source_file"
grep -Fq 'sSilentTaskWebView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, 1, 1) configuration:config];' "$source_file"

echo "[3/6] Checking upstream task classification / dwell / retry rules are intact..."
grep -Fq '常规逛一逛/浏览/去完成等即时任务，直接提交完成并领奖，无需停留15秒' "$source_file"
grep -Fq 'if ([title containsString:@"惊喜市集"] || [upperType containsString:@"JINGXI"]) {' "$source_file"
grep -Fq 'if ([lowerTitle containsString:@"安装"] || [lowerTitle containsString:@"下载"] ||' "$source_file"
grep -Fq '[cleanTitle containsString:@"添加组件"] ||' "$source_file"
grep -Fq '[cleanTitle containsString:@"给随机好友"]' "$source_file"
grep -Fq 'if (![taskStatus isEqualToString:@"FINISHED"] && !isSafeRewardTask(taskType, taskTitle)) continue;' "$source_file"
grep -Fq '当前有效%@任务已全部完成（已完成 %ld/%ld 项，其余 %ld 项需手动交互已跳过）' "$source_file"

echo "[4/6] Checking external-app tasks are no longer skipped before upstream tp-jump fallback..."
if grep -Fq 'sceneManualTitles' "$source_file"; then echo "FAIL: manual title bucket should be removed" >&2; exit 1; fi
grep -Fq 'isTpJumpCandidateV' "$source_file"
grep -Fq 'enqueueTpJumpFallbackIfNeeded();' "$source_file"
grep -Fq 'submitThirdPartyJumpMtopForJumpUrl:jumpUrl sceneCode:sceneCode taskType:taskType taskTitle:title bridge:bridge' "$source_file"

echo "[5/6] Checking earlier repeat-sign dedupe fix is preserved..."
grep -Fq 'sLastSignSendAtByKey' "$source_file"
grep -Fq 'dupSignIndexes' "$source_file"

echo "[6/6] Checking changelog and README record upstream alignment..."
grep -Fq '【领奖励与森林寻宝对齐原版 v3.3.2】' "$entry_file"
grep -Fq '领奖励 / 森林寻宝任务流程（对齐原版 v3.3.2）' "$readme_file"
if grep -Fq '【H5 浏览任务真实加载】' "$entry_file"; then echo "FAIL: stale changelog entry remains" >&2; exit 1; fi

echo "All reward/treasure upstream-alignment checks passed!"
