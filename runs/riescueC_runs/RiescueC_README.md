# RiescueC 快速入门指南

本文档记录在当前环境运行 RiescueC 的完整过程。

---

## 1. 环境准备

### 1.1 已安装的依赖

| 组件 | 路径 | 说明 |
|------|------|------|
| **RISC-V Toolchain** | `/home/zengxiyuan/riscv/bin/riscv64-unknown-elf-gcc` | GNU 编译器链 |
| **tt_spike** | `/home/zengxiyuan/Desktop/tt_spike/tt_spike` | Tenstorrent 维护的 Spike ISS |
| **whisper** | N/A | 内部 ISS（可选，需 fake 绕过） |

### 1.2 检查命令

```bash
# 检查 toolchain
/home/zengxiyuan/riscv/bin/riscv64-unknown-elf-gcc --version

# 检查 tt_spike
/home/zengxiyuan/Desktop/tt_spike/tt_spike --help | head
```

---

## 2. 项目准备

### 2.1 克隆项目（避免污染源码目录）

```bash
# 建议在独立的 run 目录中运行
mkdir -p ~/Desktop/riescue_runs
cd ~/Desktop/riescue_runs
```

### 2.2 安装 Riescue Python 包

 Riescue 已通过虚拟环境部署于：
- **venv**: `/home/zengxiyuan/Desktop/riescue_runs/venv/`
- **riescuec**: `/home/zengxiyuan/Desktop/riescue_runs/venv/bin/riescuec`

> **注意**: 源码位于 `/home/zengxiyuan/Desktop/riescue/`，需设置 `PYTHONPATH` 指向 build 目录

### 2.3 环境变量设置

```bash
export RISCV=/home/zengxiyuan/riscv
export TT_SPKE=/home/zengxiyuan/Desktop/tt_spike/tt_spike
export WHISPER_PATH=/tmp/fake_whisper  # 临时绕过
export PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH
```

> **关键**: `WHISPER_PATH` 需设为有效路径（即使不使用 whisper）。可创建一个 fake binary：
> ```bash
> touch /tmp/fake_whisper && chmod +x /tmp/fake_whisper
> echo '#!/bin/bash' > /tmp/fake_whisper
> ```

---

## 3. 运行示例测试

### 3.1 完整命令

```bash
cd /home/zengxiyuan/Desktop/riescue

PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH \
RISCV=/home/zengxiyuan/riscv \
TT_SPKE=/home/zengxiyuan/Desktop/tt_spike/tt_spike \
WHISPER_PATH=/tmp/fake_whisper \
/home/zengxiyuan/Desktop/riescue_runs/venv/bin/riescuec \
    --mode bringup \
    --isa rv64i_m \
    --run_dir /home/zengxiyuan/Desktop/riescue_runs/test_output \
    --json /home/zengxiyuan/Desktop/riescue/riescue/compliance/tests/rv_i/rv64i.json \
    --iss spike \
    --spike_path /home/zengxiyuan/Desktop/tt_spike/tt_spike \
    --spike_isa RV64IMAFDCVH \
    --third_party_spike \
    --disable_pass
```

### 3.2 命令参数说明

| 参数 | 说明 |
|------|------|
| `--mode bringup` | 使用 bringup 模式（datapath compliance） |
| `--isa rv64i_m` | 基础 ISA 规格 |
| `--run_dir` | 输出目录（避免污染源码） |
| `--json` | 测试配置文件 |
| `--iss spike` | 使用 Spike 而非 whisper |
| `--spike_path` | tt_spike 路径 |
| `--spike_isa RV64IMAFDCVH` | 匹配 toolchain 的 ISA 字符串 |
| `--third_party_spike` | 关键！避免传入 `--varch` 参数 |
| `--disable_pass` | 跳过第二轮验证（简化测试） |

### 3.3 关键输出

```
[2026-03-25T14:24:21]INFO riescue:502  	Test PASSED successfully on ISS
```

生成的测试文件：
```
test_output/
├── rv64i              # ELF 可执行文件
├── rv64i.S            # 预处理后的汇编源码
├── rv64i.ld           # 链接脚本
├── rv64i.dis          # 反汇编
├── rv64i_spike.log    # ISS 执行日志
└── rv64i.json.testlog # 测试结果
```

---

## 4. 排查与修复

### 4.1 常见错误

#### Error 1: Whisper 未找到

```
FileNotFoundError: Could not find whisper in PATH.
```

**修复**: 设置 `WHISPER_PATH` 环境变量指向任意可执行文件（见上文）

#### Error 2: tt_spike 不支持 `--varch`

```
/home/zengxiyuan/Desktop/tt_spike/tt_spike: unrecognized option --varch=vlen:256,elen:64
```

**修复**: 添加 `--third_party_spike` 参数，代码会跳过 varch 参数

#### Error 3: ISA 不匹配导致 illegal instruction

```
exception trap_illegal_instruction, epc 0x0000000080000148
*** FAILED *** (tohost = 1)
```

**修复**: 确保 `--spike_isa` 包含所有编译时启用的扩展（如 `RV64IMAFDCVH`）

#### Error 4: 测试配置缺少必需字段

```
ValueError: arch is a required field in bringup test
```

**修复**: 使用项目内置的测试配置 JSON（如 `rv_i/rv64i.json`），不要用 `default_config.json`

---

## 5. 完整流程总结

```bash
# 1. 环境准备
export RISCV=/home/zengxiyuan/riscv
export TT_SPKE=/home/zengxiyuan/Desktop/tt_spike/tt_spike
export WHISPER_PATH=/tmp/fake_whisper
export PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH

# 2. 创建输出目录
mkdir -p ~/Desktop/riescue_runs/test_output

# 3. 运行测试
/home/zengxiyuan/Desktop/riescue_runs/venv/bin/riescuec \
    --mode bringup \
    --isa rv64i_m \
    --run_dir ~/Desktop/riescue_runs/test_output \
    --json /home/zengxiyuan/Desktop/riescue/riescue/compliance/tests/rv_i/rv64i.json \
    --iss spike \
    --spike_path $TT_SPKE \
    --spike_isa RV64IMAFDCVH \
    --third_party_spike \
    --disable_pass
```

---

## 6. 参考文档

- [Riescue 官方 README](https://github.com/tenstorrent/riescue/blob/main/README.md)
- [Tenstorrent 文档](https://docs.tenstorrent.com/riescue/)
