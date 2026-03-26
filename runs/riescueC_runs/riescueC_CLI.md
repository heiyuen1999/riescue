# RiescueC 命令行选项详解

> 基于 `riescuec --help` 输出整理

---

## 1. 概述

RiescueC 是 Riescue 项目的 compliance test 生成工具，用于生成 RISC-V 架构的 compliance test。

### 基本用法

```bash
riescuec [OPTIONS]
```

---

## 2. 选项分类总结

### 2.1 核心运行选项

| 选项 | 必需 | 说明 | 常见取值 |
|------|------|------|----------|
| `--mode` | 否 | 运行模式 | `ComplianceMode.BRINGUP`, `ComplianceMode.TEST_PLAN` |
| `--run_dir`, `-rd` | **是** | 测试运行目录 | 任意有效目录路径 |
| `--json`, `-js` | **是** (bringup模式) | 测试配置文件 JSON | `rv64i.json`, `rvv.json` 等 |
| `--seed` | 否 | 随机种子 | 任意整数 |

### 2.2 ISA/架构配置

| 选项 | 必需 | 说明 | 常见取值 |
|------|------|------|----------|
| `--isa` | 否 | ISA 规范 | `rv64i_m`, `rv64gcv` 等 |
| `--compiler_march` | 否 | 编译器 march | 与 `--isa` 对应，如 `rv64imafdc` |
| `--compiler_mabi` | 否 | 编译器 ABI | `lp64d`, `lp64` 等 |

### 2.3 ISS (指令集模拟器) 配置

| 选项 | 必需 | 说明 | 常见取值 |
|------|------|------|----------|
| `--iss` | 否 | ISS 类型 | `whisper`, `spike` |
| `--spike_path` | 否 | Spike 路径 | tt_spike 路径 |
| `--spike_isa` | 否 | Spike ISA 字符串 | `RV64IMAFDCVH` |
| `--third_party_spike` | 否 | 使用第三方 spike | 标志位，避免传 `--varch` |
| `--whisper_path` | 否 | Whisper 路径 | whisper 可执行文件路径 |

### 2.4 测试生成控制

| 选项 | 说明 | 常见取值 |
|------|------|----------|
| `--exclude_instrs` | 排除的指令 | `--exclude_instrs "add,sub"` |
| `--include_extensions` | 包含的扩展 | `--include_extensions "i_ext,m_ext"` |
| `--instrs` | 指定指令 | `--instrs "add,sub,mul"` |
| `--groups` | 指定测试组 | `--groups "rv64i_load_store"` |
| `--rpt_cnt` | 每条指令重复次数 | 整数 |
| `--max_instrs_per_file` | 每个文件最大指令数 | 整数 |

### 2.5 测试环境配置

| 选项 | 说明 | 常见取值 |
|------|------|----------|
| `--test_priv_mode` | 特权模式 | `user`, `super`, `machine` |
| `--test_paging_mode` | 分页模式 | `sv48`, `sv57`, `none` |
| `--test_env` | 测试环境 | `bare_metal`, `virtualized` |
| `--test_secure_mode` | 安全模式 | `on`, `off`, `random` |

### 2.6 实验性功能

| 选项 | 说明 |
|------|------|
| `--rv_zvbb_experimental` | 启用 rv_zvbb 扩展 |
| `--rv_zvbc_experimental` | 启用 rv_zvbc 扩展 |
| `--rv_zvkg_experimental` | 启用 rv_zvkg 扩展 |
| `--vector_bringup` | 向量 bringup 模式 |
| `--fpgen_on` | 启用 FPgen |

### 2.7 输出选项

| 选项 | 说明 | 常见取值 |
|------|------|----------|
| `--output_file`, `-o` | 输出文件名 | `rv64i` |
| `--disable_pass` | 禁用第二轮验证 | 标志位 |
| `--single_assembly_file` | 输出为单一汇编文件 | 标志位 |

### 2.8 日志选项

| 选项 | 说明 | 常见取值 |
|------|------|----------|
| `--logger_level` | 日志级别 | `DEBUG`, `INFO`, `WARNING`, `ERROR` |
| `--logger_file` | 日志文件路径 | 任意有效路径 |

---

## 3. 关键选项详解

### 3.1 必须选项

#### `--run_dir RUN_DIR`
- **作用**: 指定测试运行和输出目录
- **必需**: **是**
- **说明**: 避免在源码目录生成文件，建议使用独立目录如 `~/riescue_runs/test_output`

#### `--json JSON` (bringup 模式)
- **作用**: 指定测试配置文件
- **必需**: **是** (bringup 模式)
- **说明**: 定义要生成的指令集、扩展、组等
- **示例**: `--json /path/to/riescue/riescue/compliance/tests/rv_i/rv64i.json`

### 3.2 ISS 相关选项

#### `--iss {whisper,spike}`
- **作用**: 选择 ISS
- **默认**: `whisper`
- **说明**: 必须与对应的路径配置配合使用

#### `--spike_path SPIKE_PATH`
- **作用**: 指定 spike 可执行文件路径
- **必需**: 当 `--iss spike` 时
- **说明**: tt_spike 路径: `/home/zengxiyuan/Desktop/tt_spike/tt_spike`

#### `--spike_isa SPIKE_ISA`
- **作用**: 传递给 spike 的 ISA 字符串
- **必需**: 当使用 spike 时
- **说明**: 必须与编译时的 `march` 匹配
- **示例**: `RV64IMAFDCVH`

#### `--third_party_spike`
- **作用**: 使用第三方 spike（不传 `--varch` 参数）
- **说明**: **关键选项** - 当使用 tt_spike 时必须添加，避免传入 `--varch=vlen:256,elen:64` 导致错误

### 3.3 向量测试选项

#### `--vector_bringup`
- **作用**: 启用向量 bringup 模式
- **说明**: 生成向量测试的特殊约束

#### `--isa ISA`
- **作用**: 指定 ISA 规范
- **示例**: `rv64i_m`, `rv64gcv`

---

## 4. 最小可运行示例

### 4.1 基本 scalar 测试（bringup 模式）

```bash
cd /home/zengxiyuan/Desktop/riescue

PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH \
RISCV=/home/zengxiyuan/riscv \
TT_SPKE=/home/zengxiyuan/Desktop/tt_spike/tt_spike \
WHISPER_PATH=/tmp/fake_whisper \
/home/zengxiyuan/Desktop/riescue_runs/venv/bin/riescuec \
    --mode bringup \
    --isa rv64i_m \
    --run_dir /home/zengxiyuan/Desktop/riescueC_runs/test_output \
    --json /home/zengxiyuan/Desktop/riescue/riescue/compliance/tests/rv_i/rv64i.json \
    --iss spike \
    --spike_path /home/zengxiyuan/Desktop/tt_spike/tt_spike \
    --spike_isa RV64IMAFDCVH \
    --third_party_spike \
    --disable_pass
```

### 4.2 向量测试（需要支持 RVV 的 ISS）

```bash
cd /home/zengxiyuan/Desktop/riescue

PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH \
RISCV=/home/zengxiyuan/riscv \
WHISPER_PATH=/tmp/fake_whisper \
/home/zengxiyuan/Desktop/riescue_runs/venv/bin/riescuec \
    --mode bringup \
    --isa rv64gcv \
    --run_dir /home/zengxiyuan/Desktop/riescueC_runs/vvv_output \
    --json /home/zengxiyuan/Desktop/riescue/riescue/compliance/tests/rvv/rvv.json \
    --iss spike \
    --spike_path /path/to/rvv_spike \
    --spike_isa RV64GCV \
    --vector_bringup \
    --disable_pass
```

---

## 5. 环境变量

| 变量 | 说明 |
|------|------|
| `RISCV` | RISC-V toolchain 根目录 |
| `TT_SPKE` | tt_spike 路径 |
| `WHISPER_PATH` | whisper 路径（必需，即使不使用） |
| `PYTHONPATH` | Riescue 源码 build 目录 |

---

## 6. 常见问题

### Q: whisper not found
A: 设置 `WHISPER_PATH=/tmp/fake_whisper`（见上文）

### Q: unrecognized option --varch
A: 添加 `--third_party_spike` 参数

### Q: illegal instruction
A: 确保 `--spike_isa` 包含所有编译启用的扩展

---

## 7. 测试配置文件位置

- **Scalar**: `riescue/compliance/tests/rv_i/rv64i.json`
- **Vector**: `riescue/compliance/tests/rvv/rvv.json`
- **Vector (精简)**: `riescue/compliance/tests/rvv/rv64v.json`
- **FPU**: `riescue/compliance/tests/rv32f_rv64f/`

---

*文档生成时间: 2026-03-25*
