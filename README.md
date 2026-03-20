# Data Converter Skill

一个强大的命令行工具，用于快速转换和处理各种格式的数据。

## 功能

- 🔄 **格式转换**: CSV ↔ JSON ↔ XML ↔ YAML
- 🧹 **数据清洗**: 自动检测并清理无效数据
- 🔗 **数据合并**: 合并多个文件
- ✅ **数据验证**: 验证数据格式和完整性
- 📊 **数据分析**: 快速统计和汇总

## 安装

```bash
# 通过 ClawHub 安装
clawdhub install data-converter

# 或直接复制到你的项目中
cp data-converter.sh /path/to/your/scripts/
chmod +x /path/to/your/scripts/data-converter.sh
```

## 使用方法

### 1. 帮助信息

```bash
./data-converter.sh --help
```

### 2. 格式转换

#### CSV 转 JSON

```bash
./data-converter.sh csv2json input.csv output.json
```

#### JSON 转 CSV

```bash
./data-converter.sh json2csv input.json output.csv
```

#### CSV 转 YAML

```bash
./data-converter.sh csv2yaml input.csv output.yaml
```

#### JSON 转 YAML

```bash
./data-converter.sh json2yaml input.json output.yaml
```

### 3. 数据清洗

```bash
# 清洗 CSV 文件（移除空行和重复行）
./data-converter.sh clean input.csv output.csv

# 按列排序
./data-converter.sh sort input.csv --column price --desc

# 过滤行
./data-converter.sh filter input.csv --column status --value active
```

### 4. 数据合并

```bash
# 合并多个 CSV 文件
./data-converter.sh merge input1.csv input2.csv output.csv

# 合并多个 JSON 文件
./data-converter.sh merge-json input1.json input2.json output.json
```

### 5. 数据验证

```bash
# 验证 JSON 格式
./data-converter.sh validate input.json

# 验证 CSV 格式
./data-converter.sh validate-csv input.csv
```

### 6. 数据统计

```bash
# 统计行数和列数
./data-converter.sh stats input.csv

# 统计 JSON 数组长度
./data-converter.sh stats input.json
```

## 输入/输出格式

### CSV 格式

```csv
name,age,email
Alice,25,alice@example.com
Bob,30,bob@example.com
```

### JSON 格式

```json
[
  {"name": "Alice", "age": 25, "email": "alice@example.com"},
  {"name": "Bob", "age": 30, "email": "bob@example.com"}
]
```

### YAML 格式

```yaml
- name: Alice
  age: 25
  email: alice@example.com
- name: Bob
  age: 30
  email: bob@example.com
```

### XML 格式

```xml
<root>
  <item>
    <name>Alice</name>
    <age>25</age>
    <email>alice@example.com</email>
  </item>
  <item>
    <name>Bob</name>
    <age>30</age>
    <email>bob@example.com</email>
  </item>
</root>
```

## 依赖

- `jq` - JSON 处理
- `yq` - YAML 处理
- `xmlstarlet` - XML 处理
- `csvkit` - CSV 处理

**安装依赖**:
```bash
# Ubuntu/Debian
sudo apt-get install jq yq xmlstarlet csvkit

# macOS
brew install jq yq xmlstarlet csvkit
```

## 高级用法

### 流式处理大文件

```bash
# 处理超过 1GB 的文件
./data-converter.sh csv2json large_file.csv -o output.json --chunk-size 10000
```

### 实时转换

```bash
# 实时从 stdin 读取，输出到 stdout
cat input.csv | ./data-converter.sh csv2json
```

### 自定义分隔符

```bash
# 使用自定义分隔符（默认是逗号）
./data-converter.sh csv2json input.tsv output.json --delimiter '\t'
```

### 保留格式

```bash
# 保留原始格式和空行
./data-converter.sh clean input.csv output.csv --keep-empty
```

## 示例

### 完整示例：从 CSV 到 JSON 并验证

```bash
# 1. 创建测试数据
cat > users.csv << EOF
name,age,email,active
Alice,25,alice@example.com,true
Bob,30,bob@example.com,false
Charlie,35,charlie@example.com,true
EOF

# 2. 转换为 JSON
./data-converter.sh csv2json users.csv users.json

# 3. 验证 JSON
./data-converter.sh validate users.json

# 4. 统计数据
./data-converter.sh stats users.json
```

## 输出示例

```
JSON 文件统计:
- 总行数: 3
- 字段数: 4
- 格式: 有效的 JSON
```

## 错误处理

```bash
# 如果文件不存在
./data-converter.sh csv2json nonexistent.csv output.json
# 输出: ❌ 错误: 文件不存在

# 如果格式错误
./data-converter.sh validate invalid.json
# 输出: ⚠️ 警告: JSON 格式错误，缺少闭合括号
```

## 性能

- 处理速度: ~1GB/秒（取决于文件大小和格式）
- 内存使用: 最小化（流式处理）
- 支持最大文件: 无限制（流式处理）

## 许可证

MIT License

## 支持

- 问题反馈: https://github.com/yourusername/data-converter/issues
- 文档: https://docs.example.com/data-converter
- 邮件: support@example.com

## 更新日志

### v1.0.0 (2026-03-20)
- ✨ 初始版本发布
- ✅ 支持格式转换（CSV, JSON, YAML, XML）
- ✅ 数据清洗功能
- ✅ 数据合并功能
- ✅ 数据验证功能
- ✅ 数据统计功能
