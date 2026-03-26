# RiescueD 深入静态分析

以 `fib.s` 测试为例进行完整分析。

---

## 1. 文件关系图

```
输入文件 (Source)
│
└─► /home/zengxiyuan/Desktop/riescue/riescue/dtest_framework/tests/fib.s
    (原始测试文件, ~200 行)
    │
    ▼ RiescueD 预处理
    │
生成文件 (Generated)
│
├─► fib.s ──► fib.S           (预处理后汇编源码)
│              │
│              ├─► fib.o      (目标文件)
│              │         │
│              │         └─► fib          (ELF 可执行文件)
│              │                  │
│              │                  ├─► fib.dis   (反汇编)
│              │
│              └─► fib.ld        (链接脚本/内存布局)
│
├─► 系统模块 (INC)
│  ├─► fib_eot.inc           (EOT 检测代码)
│  ├─► fib_equates.inc       (常量定义)
│  ├─► fib_loader.inc         (加载器)
│  ├─► fib_macros.inc         (宏定义)
│  ├─► fib_os.inc             (OS 模拟代码)
│  ├─► fib_scheduler.inc      (调度器)
│  ├─► fib_syscalls.inc       (系统调用模拟)
│  ├─► fib_trap_handler_m.inc (Machine 模式异常处理)
│  └─► fib_trap_handler_s.inc  (Supervisor 模式异常处理)
│
└─► 运行产物 (Runtime)
   ├─► fib_spike.log          (ISS 执行日志, ~5MB)
   └─► fib.testlog            (测试日志)
```

---

## 2. 输入 → 输出 映射表

| 类型 | 文件名 | 来源 | 作用 |
|------|--------|------|------|
| 输入 | `fib.s` | 用户编写 | 原始测试用例（核心测试逻辑） |
| 生成 | `fib.S` | RiescueD 预处理 | 扩展后的完整汇编程序 |
| 生成 | `fib.o` | GCC 编译 | 目标文件 |
| 生成 | `fib` | GCC 链接 | 可执行的 ELF 文件 |
| 生成 | `fib.ld` | RiescueD 生成 | 内存布局定义 |
| 生成 | `fib_*.inc` | RiescueD 生成 | 系统组件代码 |
| 生成 | `fib.dis` | objdump | 反汇编输出 |
| 运行 | `fib_spike.log` | Spike ISS | 执行轨迹 |
| 运行 | `fib.testlog` | RiescueD | 测试结果日志 |

---

## 3. 原始测试 → 完整程序扩展过程

### 3.1 原始测试文件 (fib.s)

```asm
;#test.name       fibonacci
;#test.category   algo

_start:
    li a0, 10        ; 计算 fib(10)
    jal ra, fib
    ; 验证结果
    li t0, 55
    bne a0, t0, fail
    j pass

fib:
    ; fibonacci 实现
    ...

pass:
    ; 来自 fib_eot.inc
fail:
    ; 来自 fib_eot.inc
```

### 3.2 RiescueD 预处理后 (fib.S)

```asm
;============================================================
; 头部：测试元数据和随机化配置
;============================================================
;#test.name       fibonacci
;#random_addr(...)
;#page_mapping(...)

;============================================================
; Section 1: 宏定义 (来自 fib_macros.inc)
;============================================================
#define PASS_ADDR  0x70000000
#define FAIL_ADDR  0x70000000
    ...

;============================================================
; Section 2: 测试代码 (用户的原始 fib.s)
;============================================================
_start:
    li a0, 10
    jal ra, fib
    bne a0, t0, fail
    j pass

fib:
    ; fibonacci 实现
    ...

;============================================================
; Section 3: OS 模拟代码 (来自 fib_os.inc)
;============================================================
; 内存管理、系统调用入口
    ...

;============================================================
; Section 4: 调度器 (来自 fib_scheduler.inc)
;============================================================
; 多核调度逻辑
    ...

;============================================================
; Section 5: 系统调用 (来自 fib_syscalls.inc)
;============================================================
; open, read, write, exit 等模拟
    ...

;============================================================
; Section 6: 异常处理 (来自 fib_trap_handler_*.inc)
;============================================================
; Machine/Supervisor 模式异常处理
    ...

;============================================================
; Section 7: EOT 检测 (来自 fib_eot.inc)
;============================================================
pass:
    li t0, PASS_ADDR
    li t1, 1
    sw t1, 0(t0)
    j .

fail:
    li t0, FAIL_ADDR
    li t1, 1
    sw t1, 0(t0)
    j .
```

---

## 4. 内存布局 (fib.ld)

```
虚拟地址空间
│
├─ 0x0000_0000 - 0x0FFF_FFFF   [保留]
│
├─ 0x7000_0000 - 0x7000_000F   [HTIF/TOHOST]
│  用途: 测试结果存储 (PASS/FAIL)
│  说明: write to this address to signal test completion
│
├─ 0x8000_0000 - 0x8000_0FFF   [.runtime]
│  用途: 主程序入口 _start
│  内容: 测试代码 + OS 代码
│
├─ 0x8000_1000 - 0x8000_1FFF   [__section_1]
│  用途: 运行时栈
│
├─ 0x8000_2000 - 0x8000_2FFF   [__section_2]
│  用途: 堆/数据区域
│
├─ 0x8000_3000 - 0x8000_3FFF   [__section_3]
│  用途: 页表 (如启用分页)
│
├─ 0x8000_4000 - 0x8000_4FFF   [__section_4]
│  用途: OS 代码扩展
│
├─ 0x8000_5000 - 0x8000_5FFF   [__section_5]
│  用途: 异常处理
│
├─ 0x8000_6000 - 0x8000_6FFF   [__section_6]
│  用途: 调度器
│
├─ 0x8000_7000 - 0x8000_7FFF   [__section_7]
│  用途: EOT 检测
│
├─ 0x0001_0000 - 0x0001_0FFF   [CLINT]
│  用途: 定时器中断 (如启用)
│
└─ 0x0002_0000 - 0x0002_0FFF   [PLIC]
   用途: 中断控制器 (如启用)
```

---

## 5. 完整映射示例

### 5.1 输入 → 生成映射

**原始 (fib.s)**
```asm
;#test.name       fibonacci
;#test.category   algo

_start:
    li a0, 10           # 计算 fib(10)
    jal ra, fib        # 调用 fib 函数
    li t0, 55          # 期望结果 = 55
    bne a0, t0, fail  # 检查结果
    j pass             # 通过

fib:
    # fibonacci 实现 (~20 行)
    mv t0, a0
    li a0, 0
    li a1, 1
1:  add t2, a0, a1
    mv a0, a1
    mv a1, t2
    addi t0, t0, -1
    bnez t0, 1b
    ret

pass:  # 来自 fib_eot.inc
fail:  # 来自 fib_eot.inc
```

**生成 (fib.S)**
```
[头部 - 测试指令]
_start: (用户原始代码)
    li a0, 10
    ...

fib: (用户原始代码)
    ...

[OS 代码 - 来自 fib_os.inc]
_init_os:
    # 初始化内存管理
    # 设置栈指针

[调度器 - 来自 fib_scheduler.inc]
_scheduler_init:
    # 初始化调度器

[系统调用 - 来自 fib_syscalls.inc]
sys_open:
    ...
sys_write:
    ...

[异常处理 - 来自 fib_trap_handler_m.inc]
_trap_handler_m:
    ...

[EOT - 来自 fib_eot.inc]
pass:
    li t0, 0x70000000
    li t1, 1
    sw t1, 0(t0)
    ebreak

fail:
    li t0, 0x70000000
    li t1, 1
    sw t1, 0(t0)
    ebreak
```

**ELF (fib)**
```
文件头: ELF64, RISC-V, little-endian

入口地址: 0x80000000 (_start)

程序头:
  LOAD 0x80000000 -> 0x80007fff (rwx)

Section headers:
  .text    0x80000000  (测试代码 + OS)
  .data    0x80008000  (数据)
  .bss     0x80009000  (未初始化数据)
```

---

## 6. 核心概念总结

- **测试指令 (Directives)**: `;#test.*` 格式的元数据，描述测试属性

- **随机化**: `;#random_addr`、`;#random_data` 自动生成测试数据

- **页表映射**: `;#page_mapping` 定义虚拟地址到物理地址的转换

- **OS 模拟**: RiescueD 内置轻量级 OS，提供内存管理、系统调用

- **多核支持**: 通过 `mp` 配置支持多处理器测试

- **EOT (End of Test)**: 通过 tohost 地址信号测试完成

- **自检模式**: `--selfcheck` 自动比较预期结果
