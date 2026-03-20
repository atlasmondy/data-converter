#!/bin/bash
# CSV 转 JSON - 修复版
csv2json() {
    local input="$1"
    local output="$2"

    if [ -z "$input" ] || [ -z "$output" ]; then
        echo -e "${RED}❌ 错误: 缺少输入或输出文件${NC}"
        exit 1
    fi

    if [ ! -f "$input" ]; then
        echo -e "${RED}❌ 错误: 文件不存在: $input${NC}"
        exit 1
    fi

    echo -e "${BLUE}🔄 正在转换: $input → $output${NC}"

    local temp_json=$(mktemp)
    local first=true

    # 读取文件，保持所有内容
    while IFS= read -r line || [ -n "$line" ]; do
        # 跳过空行
        if [ -z "$(echo "$line" | tr -d '[:space:]')" ]; then
            continue
        fi

        if [ "$first" = true ]; then
            first=false
        else
            echo "," >> "$temp_json"
        fi

        # 构建 JSON 对象
        echo "{" >> "$temp_json"

        local idx=0
        local first_field=true

        # 使用 IFS='=' 来处理带引号的字段
        IFS=',' read -r -a fields <<< "$line"

        for field in "${fields[@]}"; do
            if [ "$first_field" = true ]; then
                first_field=false
            else
                echo "," >> "$temp_json"
            fi

            # 转义引号和反斜杠
            field=$(echo "$field" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g')
            echo -n "\"$idx\":\"$field\"" >> "$temp_json"

            idx=$((idx + 1))
        done

        echo "}" >> "$temp_json"
    done < "$input"

    echo "]" >> "$temp_json"
    mv "$temp_json" "$output"

    echo -e "${GREEN}✅ 转换完成: $output${NC}"
}
