# CPU 验证 Bug 看板系统设计

## 1. 目录结构

```
~/Desktop/riescue_runs/bug_tracker/
├── data/                       # 结构化数据存储
│   ├── tests_run.json          # 每日测试运行记录
│   ├── bugs.json               # Bug 数据库
│   └── summary/
│       ├── daily_stats.csv     # 每日统计
│       └── bug_distribution.csv # Bug 类型分布
├── logs/                       # 原始日志链接/复制
│   └── 2026-03-21/
│       ├── tutorial_fib/
│       └── test_fact/
├── charts/                     # 生成的趋势图
│   ├── daily_fail_trend.png   # 每日 FAIL 趋势图
│   └── bug_type_distribution.png # Bug 类型分布饼图
├── scripts/
│   ├── log_parser.py          # Log 解析器
│   ├── bug_analyzer.py        # 数据分析
│   └── chart_generator.py    # 图表生成
└── README.md
```

---

## 2. 数据结构设计

### 2.1 测试运行记录 (tests_run.json)

```json
{
  "runs": [
    {
      "id": "20260321_001",
      "date": "2026-03-21",
      "time": "17:27:07",
      "test_name": "fib",
      "test_file": "/path/to/fib.s",
      "status": "PASSED",
      "duration_sec": 0.5,
      "seed": "697393357",
      "config": {
        "priv_mode": "machine",
        "env": "bare_metal",
        "paging": "disable"
      },
      "log_file": "tutorial_fib/fib_spike.log"
    }
  ],
  "stats": {
    "total_runs": 100,
    "passed": 95,
    "failed": 5
  }
}
```

### 2.2 Bug 数据库 (bugs.json)

```json
{
  "bugs": [
    {
      "id": "BUG001",
      "test_name": "exceptions",
      "date_detected": "2026-03-21",
      "severity": "HIGH",
      "category": "MEMORY_ACCESS",
      "description": "Load page fault when accessing 0x1000",
      "exception_type": "load_page_fault",
      "pc": "0x0000000000001000",
      "memory_addr": "0x0000000000001000",
      "reproduced": true,
      "tags": ["paging", "sv48"]
    }
  ]
}
```

### 2.3 Bug 分类

| 类别 | 说明 | 异常类型 |
|------|------|----------|
| MEMORY_ACCESS | 内存访问错误 | load_page_fault, store_page_fault |
| ILLEGAL_INSTRUCTION | 非法指令 | illegal_instruction |
| PRIVILEGE_VIOLATION | 特权违规 | privilege_violation |
| ARITHMETIC_ERROR | 算术错误 | divide_by_zero, overflow |
| TIMEOUT | 测试超时 | timeout |
| ASSERTION_FAIL | 断言失败 | assertion_failed |
| UNKNOWN | 未知错误 | unknown |

---

## 3. Log 解析方法

### 3.1 RiescueD 日志格式分析

**fib.testlog 示例**:
```
[2026-03-21T17:27:07]INFO riescue:289  test_config: env: TEST_ENV_BARE_METAL
[2026-03-21T17:27:07]INFO riescue:290  test_config: secure_mode: NON_SECURE
[2026-03-21T17:27:07]INFO riescue:291  test_config: priv: MACHINE
[2026-03-21T17:27:07]INFO riescue:502  	Test [0;30;42m PASSED [0m successfully on ISS
```

**Spike 日志 (失败时)**:
```
core   0: >>>>  load_page_fault_addr
core   0: 0x0000000000001000 (0x00000297) auipc   t0, 0x0
*** FAILED *** (tohost = 1)
```

### 3.2 解析规则

| 日志位置 | 提取字段 | 正则表达式 |
|----------|----------|------------|
| testlog | test_name | `test_config:.*testfile.*/(.*?)\.s` |
| testlog | status | `PASSED\|FAILED` |
| testlog | date | `\[(\d{4}-\d{2}-\d{2})T` |
| testlog | time | `\[.*T(\d{2}:\d{2}:\d{2})` |
| testlog | priv_mode | `test_config:.*priv:\s*(\w+)` |
| spike.log | exception | `>>>>\s+(\w+)` |
| spike.log | pc | `0x\w+\s+\((\w+)\)` |
| spike.log | failed_reason | `\*\*\* FAILED \*\*\*` |

---

## 4. 示例 Python 脚本

### 4.1 log_parser.py - 日志解析器

```python
#!/usr/bin/env python3
"""
RiescueD Log Parser
从 Riescue 测试日志中提取结构化数据
"""

import os
import re
import json
from pathlib import Path
from datetime import datetime
from typing import Optional


class RiescueLogParser:
    """解析 Riescue 测试日志"""
    
    # 异常类型映射
    EXCEPTION_PATTERNS = {
        'load_page_fault': r'load_page_fault',
        'store_page_fault': r'store_page_fault',
        'instruction_page_fault': r'instruction_page_fault',
        'illegal_instruction': r'illegal_instruction',
        'ecall': r'ecall',
        'ebreak': r'ebreak',
        'timeout': r'timeout',
    }
    
    # Bug 分类映射
    CATEGORY_MAP = {
        'load_page_fault': 'MEMORY_ACCESS',
        'store_page_fault': 'MEMORY_ACCESS',
        'instruction_page_fault': 'MEMORY_ACCESS',
        'illegal_instruction': 'ILLEGAL_INSTRUCTION',
        'ecall': 'PRIVILEGE_VIOLATION',
        'ebreak': 'ASSERTION_FAIL',
        'timeout': 'TIMEOUT',
    }
    
    def __init__(self, base_dir: str):
        self.base_dir = Path(base_dir)
        self.runs = []
        self.bugs = []
        self.bug_counter = 0
    
    def parse_testlog(self, testlog_path: Path) -> dict:
        """解析 testlog 文件"""
        result = {
            'test_name': testlog_path.parent.name,
            'status': 'UNKNOWN',
            'date': None,
            'time': None,
            'priv_mode': None,
            'env': None,
            'paging': None,
            'seed': None,
            'exception_type': None,
            'pc': None,
            'memory_addr': None,
        }
        
        with open(testlog_path, 'r') as f:
            content = f.read()
        
        # 提取日期和时间
        date_match = re.search(r'\[(\d{4}-\d{2}-\d{2})T', content)
        time_match = re.search(r'\[.*T(\d{2}:\d{2}:\d{2})', content)
        if date_match:
            result['date'] = date_match.group(1)
        if time_match:
            result['time'] = time_match.group(1)
        
        # 提取状态
        if 'PASSED' in content:
            result['status'] = 'PASSED'
        elif 'FAILED' in content:
            result['status'] = 'FAILED'
        
        # 提取配置信息
        priv_match = re.search(r'test_config:.*priv:\s*(\w+)', content)
        env_match = re.search(r'test_config:.*env:\s*(\w+)', content)
        paging_match = re.search(r'test_config:.*paging:\s*(\w+)', content)
        
        if priv_match:
            result['priv_mode'] = priv_match.group(1)
        if env_match:
            result['env'] = env_match.group(1)
        if paging_match:
            result['paging'] = paging_match.group(1)
        
        # 提取 seed
        seed_match = re.search(r'--seed\s+(\d+)', content)
        if seed_match:
            result['seed'] = seed_match.group(1)
        
        return result
    
    def parse_spike_log(self, spike_log_path: Path) -> dict:
        """解析 spike 日志，提取异常信息"""
        result = {
            'exception_type': None,
            'pc': None,
            'memory_addr': None,
            'instruction': None,
        }
        
        if not spike_log_path.exists():
            return result
        
        with open(spike_log_path, 'r') as f:
            content = f.read()
        
        # 提取异常类型
        for exc_type, pattern in self.EXCEPTION_PATTERNS.items():
            if re.search(pattern, content, re.IGNORECASE):
                result['exception_type'] = exc_type
                break
        
        # 提取 PC
        pc_match = re.search(r'>>>>\s+(\w+)', content)
        if pc_match:
            result['exception_type'] = pc_match.group(1)
        
        # 提取内存地址
        addr_match = re.search(r'(0x[0-9a-f]+)\s+\(', content)
        if addr_match:
            result['memory_addr'] = addr_match.group(1)
        
        return result
    
    def parse_test_directory(self, test_dir: Path, test_name: str = None):
        """解析测试目录"""
        # 查找 testlog
        testlog_files = list(test_dir.glob("*.testlog"))
        
        for testlog_file in testlog_files:
            test_result = self.parse_testlog(testlog_file)
            
            # 查找对应的 spike log
            spike_log = test_dir / test_result['test_name'].replace('.s', '') + '_spike.log'
            if not spike_log.exists():
                spike_log = test_dir / 'spike.log'
            
            if spike_log.exists():
                spike_result = self.parse_spike_log(spike_log)
                test_result.update(spike_result)
            
            # 设置测试名称
            if test_name:
                test_result['test_name'] = test_name
            
            self.runs.append(test_result)
            
            # 如果失败，创建 bug 记录
            if test_result['status'] == 'FAILED':
                self._create_bug_record(test_result)
    
    def _create_bug_record(self, test_result: dict):
        """创建 bug 记录"""
        self.bug_counter += 1
        bug = {
            'id': f"BUG{self.bug_counter:03d}",
            'test_name': test_result['test_name'],
            'date_detected': test_result['date'],
            'severity': 'MEDIUM',
            'category': self.CATEGORY_MAP.get(
                test_result['exception_type'], 
                'UNKNOWN'
            ),
            'exception_type': test_result.get('exception_type'),
            'pc': test_result.get('pc'),
            'memory_addr': test_result.get('memory_addr'),
            'config': {
                'priv_mode': test_result.get('priv_mode'),
                'env': test_result.get('env'),
                'paging': test_result.get('paging'),
                'seed': test_result.get('seed'),
            },
            'reproduced': True,
        }
        self.bugs.append(bug)
    
    def save(self, output_dir: Path):
        """保存解析结果"""
        output_dir.mkdir(parents=True, exist_ok=True)
        
        # 保存测试运行记录
        tests_run = {
            'runs': self.runs,
            'stats': {
                'total_runs': len(self.runs),
                'passed': sum(1 for r in self.runs if r['status'] == 'PASSED'),
                'failed': sum(1 for r in self.runs if r['status'] == 'FAILED'),
            }
        }
        
        with open(output_dir / 'tests_run.json', 'w') as f:
            json.dump(tests_run, f, indent=2)
        
        # 保存 bug 记录
        bugs_data = {'bugs': self.bugs}
        with open(output_dir / 'bugs.json', 'w') as f:
            json.dump(bugs_data, f, indent=2)
        
        print(f"Parsed {len(self.runs)} test runs")
        print(f"Found {len(self.bugs)} bugs")


def main():
    parser = RiescueLogParser('/home/zengxiyuan/Desktop/riescue_runs')
    
    # 解析所有测试目录
    test_dirs = [
        ('tutorial_fib', 'fib'),
        ('tutorial_example_test', 'example_test'),
        ('tutorial_randomization', 'randomization_test'),
        ('tutorial_virtual_memory', 'virtual_memory'),
        ('test_fact', 'fact'),
        ('test_bfs', 'bfs'),
        ('test_exceptions', 'exceptions'),
        ('test_selfcheck', 'test_selfcheck'),
        ('test_basic', 'test'),
    ]
    
    for dir_name, test_name in test_dirs:
        test_dir = parser.base_dir / dir_name
        if test_dir.exists():
            parser.parse_test_directory(test_dir, test_name)
    
    # 保存结果
    parser.save(parser.base_dir / 'data')


if __name__ == '__main__':
    main()
```

### 4.2 chart_generator.py - 图表生成器

```python
#!/usr/bin/env python3
"""
Bug 看板图表生成器
生成每日趋势图和 Bug 分布图
"""

import json
import csv
from pathlib import Path
from collections import Counter, defaultdict
from datetime import datetime, timedelta


class BugChartGenerator:
    """生成 Bug 看板图表"""
    
    def __init__(self, data_dir: str):
        self.data_dir = Path(data_dir)
        self.tests_run = []
        self.bugs = []
        self._load_data()
    
    def _load_data(self):
        """加载数据"""
        # 加载测试运行记录
        with open(self.data_dir / 'tests_run.json', 'r') as f:
            data = json.load(f)
            self.tests_run = data.get('runs', [])
        
        # 加载 bug 记录
        with open(self.data_dir / 'bugs.json', 'r') as f:
            data = json.load(f)
            self.bugs = data.get('bugs', [])
    
    def generate_daily_stats_csv(self) -> dict:
        """生成每日统计 CSV"""
        # 按日期统计
        daily_stats = defaultdict(lambda: {'total': 0, 'passed': 0, 'failed': 0})
        
        for run in self.tests_run:
            date = run.get('date', 'unknown')
            daily_stats[date]['total'] += 1
            if run['status'] == 'PASSED':
                daily_stats[date]['passed'] += 1
            elif run['status'] == 'FAILED':
                daily_stats[date]['failed'] += 1
        
        # 写入 CSV
        csv_path = self.data_dir / 'summary' / 'daily_stats.csv'
        csv_path.parent.mkdir(parents=True, exist_ok=True)
        
        with open(csv_path, 'w', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(['date', 'total', 'passed', 'failed', 'pass_rate'])
            
            for date in sorted(daily_stats.keys()):
                stats = daily_stats[date]
                pass_rate = (stats['passed'] / stats['total'] * 100) if stats['total'] > 0 else 0
                writer.writerow([
                    date,
                    stats['total'],
                    stats['passed'],
                    stats['failed'],
                    f"{pass_rate:.1f}%"
                ])
        
        return daily_stats
    
    def generate_bug_distribution_csv(self) -> dict:
        """生成 Bug 类型分布 CSV"""
        # 按类别统计
        category_counts = Counter(bug['category'] for bug in self.bugs)
        
        # 写入 CSV
        csv_path = self.data_dir / 'summary' / 'bug_distribution.csv'
        csv_path.parent.mkdir(parents=True, exist_ok=True)
        
        with open(csv_path, 'w', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(['category', 'count', 'percentage'])
            
            total_bugs = len(self.bugs)
            for category, count in category_counts.most_common():
                percentage = (count / total_bugs * 100) if total_bugs > 0 else 0
                writer.writerow([category, count, f"{percentage:.1f}%"])
        
        return category_counts
    
    def generate_charts(self):
        """生成图表（需要 matplotlib）"""
        try:
            import matplotlib.pyplot as plt
            import matplotlib
            matplotlib.use('Agg')  # 非交互式后端
        except ImportError:
            print("matplotlib not installed, skipping chart generation")
            print("Install with: pip install matplotlib")
            return
        
        # 生成每日 FAIL 趋势图
        daily_stats = self.generate_daily_stats_csv()
        
        if daily_stats:
            dates = sorted(daily_stats.keys())
            failed_counts = [daily_stats[d]['failed'] for d in dates]
            
            plt.figure(figsize=(10, 6))
            plt.plot(dates, failed_counts, marker='o', linewidth=2, color='#ff6b6b')
            plt.fill_between(dates, failed_counts, alpha=0.3, color='#ff6b6b')
            plt.title('Daily FAIL Count Trend', fontsize=14, fontweight='bold')
            plt.xlabel('Date')
            plt.ylabel('Failed Tests')
            plt.grid(True, alpha=0.3)
            plt.xticks(rotation=45)
            plt.tight_layout()
            
            chart_path = self.data_dir.parent / 'charts' / 'daily_fail_trend.png'
            chart_path.parent.mkdir(parents=True, exist_ok=True)
            plt.savefig(chart_path, dpi=150)
            plt.close()
            print(f"Generated: {chart_path}")
        
        # 生成 Bug 类型分布饼图
        category_counts = self.generate_bug_distribution_csv()
        
        if category_counts:
            plt.figure(figsize=(10, 8))
            colors = ['#ff6b6b', '#feca57', '#48dbfb', '#1dd1a1', '#5f27cd', '#ff9ff3']
            labels = list(category_counts.keys())
            sizes = list(category_counts.values())
            
            plt.pie(sizes, labels=labels, autopct='%1.1f%%', 
                   colors=colors[:len(labels)], startangle=90)
            plt.title('Bug Type Distribution', fontsize=14, fontweight='bold')
            plt.axis('equal')
            
            chart_path = self.data_dir.parent / 'charts' / 'bug_type_distribution.png'
            chart_path.parent.mkdir(parents=True, exist_ok=True)
            plt.savefig(chart_path, dpi=150)
            plt.close()
            print(f"Generated: {chart_path}")
    
    def print_summary(self):
        """打印摘要"""
        print("\n" + "="*50)
        print("Bug Tracker Summary")
        print("="*50)
        
        total = len(self.tests_run)
        passed = sum(1 for r in self.tests_run if r['status'] == 'PASSED')
        failed = sum(1 for r in self.tests_run if r['status'] == 'FAILED')
        
        print(f"\nTest Runs: {total}")
        print(f"  Passed: {passed}")
        print(f"  Failed: {failed}")
        print(f"  Pass Rate: {(passed/total*100):.1f}%" if total > 0 else "  N/A")
        
        print(f"\nBugs Found: {len(self.bugs)}")
        
        if self.bugs:
            categories = Counter(b['category'] for b in self.bugs)
            print("\nBug Categories:")
            for cat, count in categories.most_common():
                print(f"  {cat}: {count}")
        
        print("\nData Files:")
        print(f"  - {self.data_dir / 'tests_run.json'}")
        print(f"  - {self.data_dir / 'bugs.json'}")
        print(f"  - {self.data_dir / 'summary' / 'daily_stats.csv'}")
        print(f"  - {self.data_dir / 'summary' / 'bug_distribution.csv'}")


def main():
    generator = BugChartGenerator('/home/zengxiyuan/Desktop/riescue_runs/bug_tracker/data')
    
    # 生成 CSV
    generator.generate_daily_stats_csv()
    generator.generate_bug_distribution_csv()
    
    # 生成图表
    generator.generate_charts()
    
    # 打印摘要
    generator.print_summary()


if __name__ == '__main__':
    main()
```

---

## 5. 使用流程

```bash
# 1. 安装依赖
cd ~/Desktop/riescue_runs/bug_tracker
pip install matplotlib

# 2. 解析日志
python scripts/log_parser.py

# 3. 生成图表
python scripts/chart_generator.py
```

---

## 6. 示例输出

### 6.1 daily_stats.csv
```csv
date,total,passed,failed,pass_rate
2026-03-21,9,8,1,88.9%
```

### 6.2 bug_distribution.csv
```csv
category,count,percentage
MEMORY_ACCESS,1,100.0%
```

### 6.3 图表说明

**daily_fail_trend.png**: 显示每日失败测试数量的折线图，可观察趋势

**bug_type_distribution.png**: 显示各类型 Bug 所占比例的饼图，帮助定位高频问题

---

## 7. 扩展建议

1. **定时任务**: 使用 cron 每日自动解析新日志
2. **趋势分析**: 添加 7 日移动平均线
3. **邮件通知**: 失败增加时发送通知
4. **历史对比**: 与历史数据对比，发现回归
5. **Jenkins 集成**: 作为 CI 的一环
