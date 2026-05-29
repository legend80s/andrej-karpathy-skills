#!/usr/bin/env bash
set -euo pipefail

SCRIPT_NAME=$(basename "$0")
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
violations=0

for file in "$SCRIPT_DIR"/*.md; do
    fname=$(basename "$file")
    # 跳过脚本自身和 writing-guide
    [[ "$fname" == "$SCRIPT_NAME" ]] && continue
    [[ "$fname" == "writing-guide.md" ]] && continue

    in_code_block=false
    line_num=0
    file_violations=0

    while IFS= read -r line || [ -n "$line" ]; do
        line_num=$((line_num + 1))

        # 跳过第一行（可能的 YAML frontmatter）
        if [[ "$line_num" -eq 1 ]]; then
            first_line="$line"
        fi

        # 跟踪代码块状态
        if [[ "$line" =~ ^\`\`\` ]]; then
            if [[ "$in_code_block" == false ]]; then
                in_code_block=true
            else
                in_code_block=false
            fi
            continue
        fi

        # 在代码块内跳过
        [[ "$in_code_block" == true ]] && continue

        # 检查 standalone ---
        # 允许 YAML frontmatter 开始/结束标记
        if [[ "$line_num" -eq 1 && "$line" == "---" ]]; then
            continue
        fi
        # 如果第一行是 ---，第二行也是 --- 则跳过（frontmatter 结束）
        if [[ "$line_num" -eq 2 && "$first_line" == "---" && "$line" == "---" ]]; then
            continue
        fi

        if [[ "$line" =~ ^[[:space:]]*---[[:space:]]*$ ]]; then
            echo "[违规] $fname:$line_num  发现 --- 分隔线"
            file_violations=$((file_violations + 1))
        fi
    done < "$file"

    if [[ "$file_violations" -gt 0 ]]; then
        violations=$((violations + file_violations))
        echo "       → $fname 共 $file_violations 处违规"
    fi
done

if [[ "$violations" -eq 0 ]]; then
    echo "✅ 所有文件检查通过，无违规分隔线"
else
    echo "❌ 共 $violations 处违规"
fi
