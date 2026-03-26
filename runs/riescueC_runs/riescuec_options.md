# RiescueC 命令行选项分析

本文档对 RiescueC 的命令行选项进行分类总结。

---

## 1. 核心运行选项

| 选项 | 必需 | 说明 | 常见取值 |
|------|------|------|----------|
| `--mode` | 是 | 运行模式 | `bringup`, `test_plan` |
| `--run_dir` | 是 | 输出目录 | 任意有效路径 |
| `--isa` | 是 | ISA 架构 | `rv64i_m`, `rv64gcv` 等 |
| `--json` | 是 (bringup) | 测试配置文件 | `rv_i/rv64i.json` 等 |
| `--iss` | 是 | 指令集模拟器 | `whisper`, `spike` |

---

## 2. ISA/架构配置

| 选项 | 说明 | 关联选项 |
|------|------|----------|
| `--isa` | 目标 ISA 规格 | `--compiler_march` |
| `--spike_isa` | Spike ISS 的 ISA 字符串 | `--iss spike`, `--third_party_spike` |
| `--include_extensions` | 包含的扩展 | `i_ext`, `m_ext`, `zicsr` 等 |
| `--exclude_instrs` | 排除的指令 | `wfi`, `ebreak` 等 |

**示例**: `--include_extensions "i_ext,zicsr"`

---

## 3. 测试生成控制

| 选项 | 说明 | 必需 |
|------|------|------|
| `--seed` | 随机种子 | 否 |
| `--json` | 测试配置 JSON | 是 |
| `--output_file` | 输出文件名 | 否 |
| `--rpt_cnt` | 每个指令的重复次数 | 否 |
| `--max_instrs_per_file` | 单个文件最大指令数 | 否 |
| `--disable_pass` | 禁用第二轮验证 | 否 |
| `--compare_iss` | 在两个 ISS 上比较结果 | 否 |

---

## 4. ISS 相关选项

### 4.1 Spike

| 选项 | 说明 | 常见取值 |
|------|------|----------|
| `--spike_path` | Spike 可执行文件路径 | `/path/to/spike` |
| `--spike_isa` | ISA 字符串 | `RV64IMAFDCVH` |
| `--third_party_spike` | 使用公共版 Spike | 标志 |
| `--spike_args` | 额外参数 | `--misaligned` 等 |
| `--spike_max_instr` | 最大指令数 | 2000000 |

### 4.2 Whisper

| 选项 | 说明 |
|------|------|
| `--whisper_path` | Whisper 可执行文件路径 |
| `--whisper_config_json` | Whisper 配置文件 |
| `--whisper_max_instr` | 最大指令数 |

---

## 5. 编译器选项

| 选项 | 说明 | 环境变量 |
|------|------|----------|
| `--compiler_path` | 编译器路径 | `RISCV` |
| `--compiler_march` | march 参数 | |
| `--compiler_mabi` | ABI | |
| `--compiler_opts` | 额外编译参数 | |

---

## 6. 测试环境配置

| 选项 | 说明 | 取值 |
|------|------|------|
| `--test_priv_mode` | 特权模式 | `user`, `super`, `machine` |
| `--test_paging_mode` | 分页模式 | `sv48`, `sv57` |
| `--test_env` | 测试环境 | `bare_metal`, `virtualized` |
| `--test_secure_mode` | 安全模式 | `on`, `off`, `random` |
| `--supported_priv_modes` | 支持的模式 | `MSU`, `MS`, `MU`, `M` |

---

## 7. 向量测试相关

| 选项 | 说明 |
|------|------|
| `--vector_bringup` | 向量 bringup 模式 |
| `--rv_zvbb_experimental` | 启用 rv_zvbb 实验特性 |
| `--rv_zvfbfmin_experimental` | 启用 rv_zvfbfmin 实验特性 |
| `--rv_zvbc_experimental` | 启用 rv_zvbc 实验特性 |
| `--rv_zvkg_experimental` | 启用 rv_zvkg 实验特性 |

---

## 8. 日志与输出

| 选项 | 说明 |
|------|------|
| `--logger_level` | 日志级别: `DEBUG`, `INFO`, `WARNING`, `ERROR` |
| `--logger_file` | 日志文件路径 |
| `--log_test_execution` | 启用测试执行日志 |

---

## 9. 最小可运行示例

### 9.1 基本 bringup 模式

```bash
cd /home/zengxiyuan/Desktop/riescue

PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH \
RISCV=/home/zengxiyuan/riscv \
TT_SPKE=/home/zengxiyuan/Desktop/tt_spike/tt_spike \
WHISPER_PATH=/tmp/fake_whisper \
/home/zengxiyuan/Desktop/riescue_runs/venv/bin/riescuec \
    --mode bringup \
    --isa rv64i_m \
    --run_dir ~/Desktop/riescue_runs/test_output \
    --json /home/zengxiyuan/Desktop/riescue/riescue/compliance/tests/rv_i/rv64i.json \
    --iss spike \
    --spike_path /home/zengxiyuan/Desktop/tt_spike/tt_spike \
    --spike_isa RV64IMAFDCVH \
    --third_party_spike \
    --disable_pass
```

### 9.2 向量测试 (需要 whisper 支持 RVV)

```bash
PYTHONPATH=/home/zengxiyuan/Desktop/riescue/build/lib:$PYTHONPATH \
RISCV=/home/zengxiyuan/riscv \
riescuec \
    --mode bringup \
    --isa rv64gcv \
    --run_dir ~/Desktop/riescue_runs/rvv_test \
    --json rvv/rvv.json \
    --iss whisper \
    --vector_bringup \
    --seed 12345
```

---

## 10. 选项关联关系图

```
--mode (必需)
├── bringup
│   ├── --json (必需)
│   ├── --isa (必需)
│   ├── --iss (必需)
│   │   ├── spike → --spike_path, --spike_isa, --third_party_spike
│   │   └── whisper → --whisper_path, --whisper_config_json
│   └── --seed (可选)
└── test_plan
    └── --test_plan (必需)
```

---

## 11. 常见问题排查

| 问题 | 原因 | 解决方案 |
|------|------|----------|
| `whisper not found` | 未设置 WHISPER_PATH | 设置环境变量或 `--whisper_path` |
| `--varch` 不支持 | tt_spike 不支持此参数 | 添加 `--third_party_spike` |
| ISA 不匹配 | 编译与 ISS 的 ISA 不同 | 确保 `--spike_isa` 与 `--compiler_march` 一致 |
| 指令 illegal | 某些指令被排除 | 检查 `--exclude_instrs` |

---

*生成时间: 2026-03-25*
