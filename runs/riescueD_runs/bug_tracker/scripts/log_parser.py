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
    
    def parse_testlog(self, testlog_path: Path, spike_log_path: Path = None) -> dict:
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
        
        # 提取状态 - 先检查 testlog
        if 'PASSED' in content:
            result['status'] = 'PASSED'
        elif 'FAILED' in content:
            result['status'] = 'FAILED'
        
        # 如果 testlog 没有明确状态，检查 spike log
        if result['status'] == 'UNKNOWN' and spike_log_path and spike_log_path.exists():
            with open(spike_log_path, 'r') as f:
                spike_content = f.read()
            if '*** FAILED ***' in spike_content:
                result['status'] = 'FAILED'
            elif 'tohost' in spike_content:
                # 检查 tohost 值
                tohost_match = re.search(r'tohost\s*=\s*(\d+)', spike_content)
                if tohost_match and tohost_match.group(1) != '0':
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
            # 查找对应的 spike log
            spike_name = testlog_file.stem + '_spike.log'
            spike_log = test_dir / spike_name
            if not spike_log.exists():
                spike_log = test_dir / 'spike.log'
            
            test_result = self.parse_testlog(testlog_file, spike_log)
            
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
    
    # 保存结果到 bug_tracker/data 目录
    output_dir = Path('/home/zengxiyuan/Desktop/riescue_runs/bug_tracker/data')
    parser.save(output_dir)


if __name__ == '__main__':
    main()
