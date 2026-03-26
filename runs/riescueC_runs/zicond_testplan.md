# TestPlan: zicond

## 概述
- **名称**: zicond
- **描述**: Covers ZICOND behavior
- **场景数量**: 26

---

## 场景列表

### 基本指令测试 (1-8)

| # | 场景ID | 描述 |
|---|--------|------|
| 1 | SID_EXCEP_01_EQZ_RS1_NZ | czero.eqz: RS1≠0, RS2=0 → 返回 0 |
| 2 | SID_EXCEP_01_EQZ_RS1_Z | czero.eqz: RS1=0, RS2=0 → 返回 0 |
| 3 | SID_EXCEP_01_NEZ_RS1_NZ | czero.nez: RS1≠0, RS2≠0 → 返回 0 |
| 4 | SID_EXCEP_01_NEZ_RS1_Z | czero.nez: RS1=0, RS2≠0 → 返回 0 |
| 5 | SID_EXCEP_02_EQZ_RS1_NZ | czero.eqz: RS1≠0, RS2≠0 → 返回 RS1 |
| 6 | SID_EXCEP_02_EQZ_RS1_Z | czero.eqz: RS1=0, RS2≠0 → 返回 0 |
| 7 | SID_EXCEP_02_NEZ_RS1_Z | czero.nez: RS1≠0, RS2=0 → 返回 RS1 |
| 8 | SID_EXCEP_02_NEZ_RS1_NZ | czero.nez: RS1=0, RS2=0 → 返回 0 |

### ADD 操作测试 (9-10)

| # | 场景ID | 描述 |
|---|--------|------|
| 9 | SID_EXCEP_04_EQZ_PASSING_ADD | czero.eqz 条件=0 → 返回 0 |
| 10 | SID_EXCEP_04_EQZ_FAILING_ADD | czero.eqz 条件≠0 → 返回 ADD 结果 |

### SUB 操作测试 (11-14)

| # | 场景ID | 描述 |
|---|--------|------|
| 11 | SID_EXCEP_04_NEZ_PASSING_SUB | czero.nez 条件≠0 → 返回 0 |
| 12 | SID_EXCEP_04_NEZ_FAILING_SUB | czero.nez 条件=0 → 返回 SUB 结果 |
| 13 | SID_EXCEP_04_EQZ_PASSING_SUB | czero.eqz 条件=0 → 返回 0 |
| 14 | SID_EXCEP_04_EQZ_FAILING_SUB | czero.eqz 条件≠0 → 返回 SUB 结果 |

### AND/XOR 操作测试 (15-24)

| # | 场景ID | 操作 | 描述 |
|---|--------|------|------|
| 15 | SID_EXCEP_04_NEZ_PASSING_ADD | AND | czero.nez 条件≠0 → 返回 0 |
| 16 | SID_EXCEP_04_NEZ_FAILING_ADD | AND | czero.nez 条件=0 → 返回 AND 结果 |
| 17 | SID_EXCEP_04_EQZ_PASSING_AND | XOR | czero.eqz 条件=0 → 返回 0 |
| 18 | SID_EXCEP_04_EQZ_FAILING_AND | XOR | czero.eqz 条件≠0 → 返回 AND 结果 |
| 19 | SID_EXCEP_04_EQZ_PASSING_XOR | | czero.eqz 条件=0 → 返回 0 |
| 20 | SID_EXCEP_04_EQZ_FAILING_XOR | | czero.eqz 条件≠0 → 返回 XOR 结果 |
| 21 | SID_EXCEP_04_NEZ_PASSING_AND | | czero.nez 条件≠0 → 返回 0 |
| 22 | SID_EXCEP_04_NEZ_FAILING_AND | | czero.nez 条件=0 → 返回 AND 结果 |
| 23 | SID_EXCEP_04_NEZ_PASSING_XOR | | czero.nez 条件≠0 → 返回 0 |
| 24 | SID_EXCEP_04_NEZ_FAILING_XOR | | czero.nez 条件=0 → 返回 XOR 结果 |

### MUX 选择测试 (25-26)

| # | 场景ID | 描述 |
|---|--------|------|
| 25 | SID_EXCEP_04_2_1_MUX_SELECT_0 | 2选1 MUX 选择 input0 |
| 26 | SID_EXCEP_04_2_1_MUX_SELECT_1 | 2选1 MUX 选择 input1 |

---

## 环境配置 (所有场景)

```
reg_widths: [64]
priv_modes: [M, S, U]
paging_modes: [DISABLED, SV39, SV48, SV57]
page_sizes: [4K, 2M, 1G]
min_num_harts: 1
virtualized: [True, False]
deleg_excp_to: [M, S, U]
max_test_runs: 1000000
```

---

## 核心指令

### czero.eqz
- **语法**: `czero.eqz rd, rs1, rs2`
- **语义**: 如果 `rs2 == 0`，返回 0；否则返回 `rs1`

### czero.nez
- **语法**: `czero.nez rd, rs1, rs2`
- **语义**: 如果 `rs2 != 0`，返回 0；否则返回 `rs1`

---

*生成于 2026-03-25*
