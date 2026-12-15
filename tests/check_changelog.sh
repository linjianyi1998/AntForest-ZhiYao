#!/bin/sh
set -eu
root="$(dirname "$0")/.."
entry_file="$root/PortEntry.m"
makefile="$root/Makefile"
workflow="$root/.github/workflows/build.yml"

echo "[1/3] Checking the in-app changelog lists every new feature of v3.4.0..."
grep -Fq '@"知遥专属版 · v3.4.0",' "$entry_file"
grep -Fq '@"1. 长按绿叶，常驻后台",' "$entry_file"
grep -Fq '@"2. 蚂蚁新村：小摊回到原来的好友家",' "$entry_file"
grep -Fq '@"3. 蚂蚁庄园：可以关掉“雇佣好友小鸡”",' "$entry_file"
grep -Fq '@"4. 自动收取和后台循环，默认关闭",' "$entry_file"
grep -Fq '@"5. 请求排队发送，不再连发",' "$entry_file"
grep -Fq '@"6. 扫描更稳",' "$entry_file"
grep -Fq '@"7. 日志改成写文件",' "$entry_file"
grep -Fq '@"8. 自动识别支付宝的接口类",' "$entry_file"
grep -Fq '@"9. 抓包开关",' "$entry_file"

echo "[2/3] Checking the version shown in the panel matches..."
grep -Fq '@"当前版本：知遥专属版 · v3.4.0"' "$entry_file"
grep -Fq '@"当前版本：v3.4.0 能量雨画布探针版"' "$entry_file"
grep -Fq '@"当前版本：v3.4.0 能量雨探针版"' "$entry_file"

echo "[3/3] Checking the version number is consistent across the build..."
grep -Fq 'VERSION := v3.4.0' "$makefile"
grep -Fq 'build/AntForestPort-v3.4.0.dylib' "$workflow"
grep -Fq 'name: AntForestPort-v3.4.0-ZhiYao' "$workflow"

echo "All changelog checks passed successfully!"
