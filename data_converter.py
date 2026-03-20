#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Data Converter Skill v2.0
一个强大的命令行工具，用于快速转换和处理各种格式的数据
作者: Atlas AI Agent
版本: 2.0.0
"""

import sys
import json
import csv
import argparse
from pathlib import Path
from typing import List, Dict, Any

class DataConverter:
    """数据转换器类"""

    def __init__(self):
        self.version = "2.0.0"

    def print_help(self):
        """打印帮助信息"""
        help_text = f"""
==========================================
📊 Data Converter v{self.version}
==========================================

功能:
  🔄 格式转换: CSV ↔ JSON
  🧹 数据清洗: 自动检测并清理无效数据
  🔗 数据合并: 合并多个文件
  ✅ 数据验证: 验证数据格式和完整性
  📊 数据统计: 快速统计和汇总

使用方法:
  {sys.argv[0]} <command> [options] [input] [output]

命令:
  csv2json    CSV 转 JSON
  json2csv    JSON 转 CSV
  clean       数据清洗
  merge       合并文件
  validate    验证数据
  stats       统计数据
  help        显示此帮助

示例:
  {sys.argv[0]} csv2json input.csv output.json
  {sys.argv[0]} json2csv input.json output.csv
  {sys.argv[0]} clean input.csv output.csv
  {sys.argv[0]} merge file1.csv file2.csv output.csv
  {sys.argv[0]} validate data.json

==========================================
"""
        print(help_text)

    def check_dependencies(self):
        """检查依赖"""
        if sys.version_info < (3, 6):
            print("❌ 错误: 需要Python 3.6+")
            return False
        return True

    def csv_to_json(self, input_file: str, output_file: str):
        """CSV 转 JSON"""
        try:
            print(f"🔄 正在转换: {input_file} → {output_file}")

            with open(input_file, 'r', newline='', encoding='utf-8') as infile, \
                 open(output_file, 'w', encoding='utf-8') as outfile:

                reader = csv.DictReader(infile)

                if not reader.fieldnames:
                    print("❌ 错误: CSV 文件为空或格式错误")
                    return

                data = [row for row in reader]
                json.dump(data, outfile, indent=2, ensure_ascii=False)

            print(f"✅ 转换完成: {output_file}")
            print(f"   元素数: {len(data)}")

        except FileNotFoundError:
            print(f"❌ 错误: 文件不存在: {input_file}")
        except Exception as e:
            print(f"❌ 错误: {e}")

    def json_to_csv(self, input_file: str, output_file: str):
        """JSON 转 CSV"""
        try:
            print(f"🔄 正在转换: {input_file} → {output_file}")

            with open(input_file, 'r', encoding='utf-8') as infile, \
                 open(output_file, 'w', newline='', encoding='utf-8') as outfile:

                data = json.load(infile)

                if isinstance(data, dict):
                    # 单个对象
                    fieldnames = list(data.keys())
                    writer = csv.DictWriter(outfile, fieldnames=fieldnames)
                    writer.writeheader()
                    writer.writerow(data)
                elif isinstance(data, list):
                    # 数组
                    if len(data) > 0 and isinstance(data[0], dict):
                        fieldnames = list(data[0].keys())
                        writer = csv.DictWriter(outfile, fieldnames=fieldnames)
                        writer.writeheader()
                        writer.writerows(data)
                    else:
                        print("❌ 错误: JSON 数组包含非字典元素")
                        return
                else:
                    print("❌ 错误: 无效的 JSON 格式")
                    return

            print(f"✅ 转换完成: {output_file}")

        except FileNotFoundError:
            print(f"❌ 错误: 文件不存在: {input_file}")
        except Exception as e:
            print(f"❌ 错误: {e}")

    def clean_data(self, input_file: str, output_file: str):
        """数据清洗"""
        try:
            print(f"🧹 正在清洗: {input_file} → {output_file}")

            with open(input_file, 'r', newline='', encoding='utf-8') as infile, \
                 open(output_file, 'w', newline='', encoding='utf-8') as outfile:

                reader = csv.DictReader(infile)
                writer = csv.DictWriter(outfile, fieldnames=reader.fieldnames)
                writer.writeheader()

                for row in reader:
                    # 过滤空行
                    if any(row.values()):
                        writer.writerow(row)

            print(f"✅ 清洗完成: {output_file}")

        except FileNotFoundError:
            print(f"❌ 错误: 文件不存在: {input_file}")
        except Exception as e:
            print(f"❌ 错误: {e}")

    def merge_files(self, output_file: str, *input_files):
        """合并文件"""
        try:
            if not input_files:
                print("❌ 错误: 缺少输入文件")
                return

            print(f"🔗 正在合并 {len(input_files)} 个文件 → {output_file}")

            # 读取所有文件
            all_rows = []
            all_fieldnames = set()

            for input_file in input_files:
                with open(input_file, 'r', newline='', encoding='utf-8') as f:
                    reader = csv.DictReader(f)
                    if reader.fieldnames:
                        all_fieldnames.update(reader.fieldnames)
                    all_rows.extend([row for row in reader])

            # 写入合并结果
            with open(output_file, 'w', newline='', encoding='utf-8') as f:
                writer = csv.DictWriter(f, fieldnames=list(all_fieldnames))
                writer.writeheader()
                writer.writerows(all_rows)

            print(f"✅ 合并完成: {output_file}")

        except Exception as e:
            print(f"❌ 错误: {e}")

    def validate_data(self, input_file: str):
        """验证数据"""
        try:
            print(f"✅ 正在验证: {input_file}")

            with open(input_file, 'r', encoding='utf-8') as f:
                content = f.read().strip()

                if not content:
                    print("❌ 文件为空")
                    return

                if input_file.endswith('.json'):
                    data = json.loads(content)

                    if isinstance(data, list):
                        print(f"✓ JSON 格式有效")
                        print(f"  类型: 数组, 元素数: {len(data)}")

                        if len(data) > 0 and len(data) <= 3:
                            print(f"\n内容:")
                            for i, item in enumerate(data, 1):
                                print(f"  [{i}] {item}")

                    elif isinstance(data, dict):
                        print(f"✓ JSON 格式有效")
                        print(f"  类型: 对象, 字段数: {len(data)}")

                        if len(data) <= 5:
                            print(f"\n内容:")
                            for key, value in data.items():
                                print(f"  {key}: {value}")

                elif input_file.endswith('.csv'):
                    reader = csv.DictReader(content.splitlines() if '\n' in content else input_file)
                    if reader.fieldnames:
                        row_count = sum(1 for _ in reader)
                        print(f"✓ CSV 格式有效")
                        print(f"  行数: {row_count}")
                        print(f"  列数: {len(reader.fieldnames)}")

        except json.JSONDecodeError:
            print("❌ JSON 格式无效")
        except Exception as e:
            print(f"❌ 错误: {e}")

    def get_stats(self, input_file: str):
        """统计数据"""
        try:
            print(f"📊 正在统计: {input_file}")

            with open(input_file, 'r', encoding='utf-8') as f:
                content = f.read().strip()

                if not content:
                    print("⚠️  文件为空")
                    return

                if input_file.endswith('.json'):
                    data = json.loads(content)

                    if isinstance(data, list):
                        print(f"类型: 数组")
                        print(f"元素数: {len(data)}")

                        if len(data) > 0:
                            print(f"\n前3个元素:")
                            for i, item in enumerate(data[:3], 1):
                                print(f"  [{i}] {item}")

                    elif isinstance(data, dict):
                        print(f"类型: 对象")
                        print(f"字段数: {len(data)}")

                        print(f"\n字段列表:")
                        for key in sorted(data.keys()):
                            value = data[key]
                            print(f"  - {key}: {value}")

                elif input_file.endswith('.csv'):
                    reader = csv.DictReader(content.splitlines() if '\n' in content else input_file)
                    if reader.fieldnames:
                        row_count = sum(1 for _ in reader)
                        unique_values = {}

                        for field in reader.fieldnames:
                            values = set()
                            reader.seek(0)
                            for row in reader:
                                values.add(row.get(field, ''))

                            if len(values) > 0:
                                unique_values[field] = len(values)

                        print(f"类型: CSV 表格")
                        print(f"行数: {row_count}")
                        print(f"列数: {len(reader.fieldnames)}")
                        print(f"\n每列唯一值数:")
                        for field, count in unique_values.items():
                            print(f"  {field}: {count}")

        except Exception as e:
            print(f"❌ 错误: {e}")

    def run(self):
        """运行主程序"""
        if not self.check_dependencies():
            return

        parser = argparse.ArgumentParser(
            description='数据转换器 - 快速转换和处理各种格式的数据',
            formatter_class=argparse.RawDescriptionHelpFormatter,
            epilog="""
示例:
  %(prog)s csv2json input.csv output.json
  %(prog)s json2csv input.json output.csv
  %(prog)s clean input.csv output.csv
  %(prog)s merge file1.csv file2.csv output.csv
  %(prog)s validate data.json
            """
        )

        parser.add_argument('command', nargs='?', help='执行命令')
        parser.add_argument('input', nargs='?', help='输入文件')
        parser.add_argument('output', nargs='?', help='输出文件')
        parser.add_argument('files', nargs='*', help='要合并的文件')

        args = parser.parse_args()

        # 显示帮助
        if not args.command or args.command == 'help':
            self.print_help()
            return

        # 执行命令
        converter = DataConverter()

        if args.command == 'csv2json':
            converter.csv_to_json(args.input, args.output)

        elif args.command == 'json2csv':
            converter.json_to_csv(args.input, args.output)

        elif args.command == 'clean':
            converter.clean_data(args.input, args.output)

        elif args.command == 'merge':
            converter.merge_files(args.output, *args.files)

        elif args.command == 'validate':
            converter.validate_data(args.input)

        elif args.command == 'stats':
            converter.get_stats(args.input)

        else:
            print(f"❌ 错误: 未知命令 '{args.command}'")
            self.print_help()

if __name__ == '__main__':
    converter = DataConverter()
    converter.run()
