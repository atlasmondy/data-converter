#!/bin/bash
# Data Converter Skill v1.1 - 简化版（仅依赖 jq）
# 一个强大的命令行工具，用于快速转换和处理各种格式的数据

VERSION="1.1.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查依赖
check_dependencies() {
    local missing_deps=()

    if ! command -v jq &> /dev/null; then
        missing_deps+=("jq")
    fi

    if [ ${#missing_deps[@]} -gt 0 ]; then
        echo -e "${RED}❌ 缺少依赖:${NC}"
        for dep in "${missing_deps[@]}"; do
            echo "   - $dep"
        done
        echo ""
        echo -e "${YELLOW}💡 安装命令:${NC}"
        if [[ "$OSTYPE" == "linux-gnu"* ]]; then
            echo "   sudo apt-get install jq"
        elif [[ "$OSTYPE" == "darwin"* ]]; then
            echo "   brew install jq"
        elif [[ "$OSTYPE" == "msys"* ]] || [[ "$OSTYPE" == "win32"* ]]; then
            echo "   scoop install jq"
        fi
        return 1
    fi

    return 0
}

# 打印帮助信息
print_help() {
    echo "=========================================="
    echo "📊 Data Converter v$VERSION"
    echo "=========================================="
    echo ""
    echo "功能:"
    echo "  🔄 格式转换: CSV ↔ JSON"
    echo "  🧹 数据清洗: 自动检测并清理无效数据"
    echo "  🔗 数据合并: 合并多个文件"
    echo "  ✅ 数据验证: 验证数据格式和完整性"
    echo "  📊 数据统计: 快速统计和汇总"
    echo ""
    echo "使用方法:"
    echo "  $0 <command> [options] [input] [output]"
    echo ""
    echo "命令:"
    echo "  csv2json    CSV 转 JSON"
    echo "  json2csv    JSON 转 CSV"
    echo "  clean       数据清洗"
    echo "  merge       合并文件"
    echo "  validate    验证数据"
    echo "  stats       统计数据"
    echo "  help        显示此帮助"
    echo ""
    echo "示例:"
    echo "  $0 csv2json input.csv output.json"
    echo "  $0 json2csv input.json output.csv"
    echo "  $0 clean input.csv output.csv"
    echo "  $0 merge file1.csv file2.csv output.csv"
    echo "  $0 validate data.json"
    echo ""
    echo "=========================================="
}

# CSV 转 JSON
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

    # 读取表头
    local header=$(head -1 "$input")

    # 读取数据行
    local temp_json=$(mktemp)
    local temp_data=$(mktemp)

    {
        echo "["
        local first=true
        while IFS=, read -r line; do
            # 跳过空行
            if [ -z "$(echo "$line" | tr -d '[:space:]')" ]; then
                continue
            fi

            if [ "$first" = true ]; then
                first=false
            else
                echo ","
            fi

            # 构建 JSON 对象
            local IFS=','
            local json_row="{$"
            local first_field=true
            local idx=0

            for field in $line; do
                if [ "$first_field" = true ]; then
                    first_field=false
                else
                    json_row+=","
                fi

                # 转义引号和反斜杠
                field=$(echo "$field" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g')
                json_row+="\"$idx\":\"$field\""
                idx=$((idx + 1))
            done

            json_row+="}"
            echo "$json_row"
        done
        echo "]"
    } > "$temp_json"

    mv "$temp_json" "$output"
    echo -e "${GREEN}✅ 转换完成: $output${NC}"
}

# JSON 转 CSV
json2csv() {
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

    local temp_csv=$(mktemp)

    # 提取表头（所有对象的第一个字段名）
    local headers=$(jq -r 'if (type == "array" and length > 0) then keys[0] else "value" end' "$input")

    # 构建表头行
    echo "$headers" > "$temp_csv"

    # 提取所有行
    jq -r 'if type == "array" then .[] else . end' "$input" | jq -r 'to_entries | .[] | "\(.key),\(.value)"' | \
        while IFS=',' read -r key value; do
            # 转义 CSV 中的逗号和引号
            value=$(echo "$value" | sed 's/,/\\,/g' | sed 's/"/""/g')
            echo "$key,$value"
        done >> "$temp_csv"

    mv "$temp_csv" "$output"
    echo -e "${GREEN}✅ 转换完成: $output${NC}"
}

# 数据清洗
clean() {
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

    echo -e "${BLUE}🧹 正在清洗: $input → $output${NC}"

    awk 'NF > 0' "$input" > "$output"
    echo -e "${GREEN}✅ 清洗完成: $output${NC}"
}

# 数据合并
merge() {
    local output="$1"
    shift
    local files=("$@")

    if [ -z "$files" ] || [ -z "$output" ]; then
        echo -e "${RED}❌ 错误: 缺少输出文件或输入文件${NC}"
        exit 1
    fi

    echo -e "${BLUE}🔗 正在合并 ${#files[@]} 个文件 → $output${NC}"

    # 合并 CSV 文件
    cat "${files[@]}" > "$output"

    echo -e "${GREEN}✅ 合并完成: $output${NC}"
}

# 数据验证
validate() {
    local input="$1"

    if [ -z "$input" ]; then
        echo -e "${RED}❌ 错误: 缺少输入文件${NC}"
        exit 1
    fi

    echo -e "${BLUE}✅ 正在验证: $input${NC}"

    if [[ "$input" == *.json ]]; then
        if jq empty "$input" 2>/dev/null; then
            local type=$(jq -r 'type' "$input")
            if [ "$type" == "array" ]; then
                local count=$(jq 'length' "$input")
                echo -e "${GREEN}✓ JSON 格式有效${NC}"
                echo "  类型: 数组, 元素数: $count"
            elif [ "$type" == "object" ]; then
                local fields=$(jq 'length' "$input")
                echo -e "${GREEN}✓ JSON 格式有效${NC}"
                echo "  类型: 对象, 字段数: $fields"
            fi
        else
            echo -e "${RED}❌ JSON 格式无效${NC}"
            return 1
        fi
    elif [[ "$input" == *.csv ]]; then
        if grep -q . "$input"; then
            local lines=$(wc -l < "$input")
            local cols=$(head -1 "$input" | wc -c)
            echo -e "${GREEN}✓ CSV 格式有效${NC}"
            echo "  行数: $lines"
            echo "  列数: $cols"
        else
            echo -e "${RED}❌ CSV 文件为空${NC}"
            return 1
        fi
    else
        echo -e "${YELLOW}⚠️  警告: 未知文件格式${NC}"
    fi
}

# 数据统计
stats() {
    local input="$1"

    if [ -z "$input" ]; then
        echo -e "${RED}❌ 错误: 缺少输入文件${NC}"
        exit 1
    fi

    echo -e "${BLUE}📊 正在统计: $input${NC}"

    if [[ "$input" == *.json ]]; then
        if command -v jq &> /dev/null; then
            local type=$(jq -r 'type' "$input")
            if [ "$type" == "array" ]; then
                local count=$(jq 'length' "$input")
                echo "类型: 数组"
                echo "元素数: $count"

                if [ $count -gt 0 ]; then
                    echo ""
                    echo "示例元素:"
                    jq '.[0]' "$input" | sed 's/^/  /'
                fi
            elif [ "$type" == "object" ]; then
                local fields=$(jq 'length' "$input")
                echo "类型: 对象"
                echo "字段数: $fields"
            fi
        fi
    elif [[ "$input" == *.csv ]]; then
        local lines=$(wc -l < "$input")
        local cols=$(head -1 "$input" | wc -c)
        local unique_values=$(tail -n +2 "$input" | sort -u | wc -l)

        echo "类型: CSV 表格"
        echo "行数: $lines"
        echo "列数: $cols"
        echo "唯一值数: $unique_values"
    fi
}

# 主函数
main() {
    # 检查依赖
    check_dependencies || exit 1

    # 显示帮助
    if [ -z "$1" ] || [ "$1" == "help" ] || [ "$1" == "--help" ] || [ "$1" == "-h" ]; then
        print_help
        exit 0
    fi

    # 执行命令
    case "$1" in
        csv2json)
            csv2json "$2" "$3"
            ;;
        json2csv)
            json2csv "$2" "$3"
            ;;
        clean)
            clean "$2" "$3" "$4"
            ;;
        merge)
            shift
            merge "$1" "$@"
            ;;
        validate)
            validate "$2"
            ;;
        stats)
            stats "$2"
            ;;
        *)
            echo -e "${RED}❌ 错误: 未知命令 '$1'${NC}"
            echo ""
            print_help
            exit 1
            ;;
    esac
}

# 运行主函数
main "$@"
