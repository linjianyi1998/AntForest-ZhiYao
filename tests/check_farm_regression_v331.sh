#!/bin/sh
set -eu

# 芭芭农场回归校验：锁死 3.3.1 相对 3.2.10 的四处退化 + 签到空壳，任何一处被改回去都必须让 CI 红。
# 背景：3.3.1 收不完肥料，根因不在服务端，而是下面四条自己把任务流掐断了。

manager_file="$(dirname "$0")/../antforest/AntForestManager.m"

echo "[1/5] 果园 RPC 不得被 isManorResponse 判成蚂蚁庄园..."
grep -Fq 'BOOL isOrchardOp' "$manager_file"
grep -Fq 'if (isOrchardOp) return NO;' "$manager_file"

guard_line=$(grep -n 'if (isOrchardOp) return NO;' "$manager_file" | head -1 | cut -d: -f1)
antfarm_line=$(grep -n 'if (\[opType containsString:@"com.alipay.antfarm"\]' "$manager_file" | head -1 | cut -d: -f1)
if [ -z "$guard_line" ] || [ -z "$antfarm_line" ]; then
    echo "❌ 找不到 isOrchardOp 守卫或 antfarm 庄园分支" >&2
    exit 1
fi
if [ "$guard_line" -ge "$antfarm_line" ]; then
    echo "❌ isOrchardOp 守卫(行 $guard_line)必须排在 antfarm 庄园判定(行 $antfarm_line)之前" >&2
    exit 1
fi
echo "   守卫行 $guard_line < 庄园分支行 $antfarm_line"

echo "[2/5] PortEntry 不得把果园回包判给庄园..."
entry_file="$(dirname "$0")/../PortEntry.m"
grep -Fq 'BOOL isOrchardRpcResp' "$entry_file"
grep -Fq 'BOOL isManorByData = !isOrchardRpcResp &&' "$entry_file"

echo "[3/5] 农场任务准入：不得无条件 continue，必须走 isSafeFarmTask 白名单..."
grep -Fq 'if (!(self.farmBridge ?: self.rewardTaskBridge ?: self.jsBridge)) continue;' "$manager_file"
grep -Fq '!isSafeFarmTask(taskType, taskTitle)) continue;' "$manager_file"
# handleFarmResponse 也不得早退农场自身 op
grep -Fq 'BOOL isFarmOwnRpc' "$manager_file"
grep -Fq 'if (!isFarmOwnRpc && !hasFarmSpecificField &&' "$manager_file"

echo "[4/5] 农场重试与停留策略：retries 上限 3，默认停留 15 秒，签到判定三选一..."
grep -Fq 'if (retries >= 3)' "$manager_file"
grep -Fq 'seconds = isInstantAction ? 0 : 15;' "$manager_file"
grep -Fq 'contCount || i == 0' "$manager_file"

echo "[5/5] 农场签到必须真的发包，不能只打日志..."
# 3.2.10 与 3.3.1 原版的 signFarmDailyWithKey 只 recordStage，签到奖励永远拿不到
grep -Fq 'com.alipay.antfarm.orchardSign' "$manager_file"
grep -Fq 'safeFlushBridge:bridge message:signArg url:url' "$manager_file"

echo "✅ Baba Farm 3.3.1 regression guards all present."
