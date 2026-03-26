#!/usr/bin/env python3
"""
Bug 看板图表生成器
生成每日趋势图和 Bug 分布图
"""

import json
import csv
from pathlib import Path
from collections import Counter, defaultdict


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
