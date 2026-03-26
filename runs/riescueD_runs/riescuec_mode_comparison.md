# RiescueC 模式对比：bringup vs test_plan

## 核心区别

| 特性 | bringup | test_plan |
|------|---------|-----------|
| **用途** | 快速验证/datapath compliance | 完整的功能测试 |
| **输入** | `--json` 配置文件 | `--test_plan` 测试计划名称 |
| **测试内容** | 随机指令生成 | 预定义的测试场景 |
| **配置方式** | JSON 文件定义扩展/指令 | coretp 注册的测试计划 |

---

## bringup 模式

### 工作原理
1. 读取 JSON 配置文件（如 `rv_i/rv64i.json`）
2. 根据配置的扩展/指令组随机生成测试用例
3. 支持第二轮验证（对比两个 ISS 的结果）

### 必需参数
```bash
--mode bringup
--json <配置文件>
--isa <ISA规格>
--iss <whisper|spike>
```

### 示例命令
```bash
riescuec \
    --mode bringup \
    --isa rv64i_m \
    --json rv_i/rv64i.json \
    --iss spike \
    --run_dir ./output \
    --disable_pass
```

### 适用场景
- 验证 ISA 基本指令功能
- Datapath compliance 测试
- 快速原型验证

---

## test_plan 模式

### 工作原理
1. 从 coretp 加载预定义的测试计划（如 `zicond`, `zicsr`）
2. 根据测试计划生成特定场景的测试用例
3. 支持更复杂的特权模式、分页、安全模式测试

### 必需参数
```bash
--mode test_plan
--test_plan <计划名称>
--isa <ISA规格>
```

### 可用测试计划列表
```
paging, sstc, svadu, svade, svinval, za64rs,
zicond, zkt, zimop_zcmop, zifencei,
zicbom_zicboz_zicbop_zic64b, zicntr_zihpm_sscounterenw,
sscofpmf, h, ssu64xl, smstateen_ssstateen,
zihintntl, zawrs, zihintpause, zicsr, svnapot
```

### 示例命令
```bash
riescuec \
    --mode test_plan \
    --test_plan zicond \
    --isa rv64imfda_zicsr_zicond \
    --run_dir ./output
```

### 适用场景
- 特定扩展的完整 compliance 测试
- 验证特权指令、虚拟内存等复杂功能
- 正式认证测试

---

## 对比示例

### bringup: 生成随机算术指令测试
```bash
--json rv_i/rv64i.json
--include_groups "vector_int_arithmetic"
→ 随机生成 add, sub, mul 等指令
```

### test_plan: 生成条件指令测试
```bash
--test_plan zicond
→ 生成专门测试 Zicond 扩展（条件跳转）的测试用例
```

---

## 选择建议

| 场景 | 推荐模式 |
|------|----------|
| 初次验证 toolchain / ISS | bringup |
| 快速 datapath 测试 | bringup + --disable_pass |
| 特定扩展认证（Zicsr, Zifencei 等） | test_plan |
| 完整 compliance 测试套件 | test_plan |
| 虚拟内存/特权模式测试 | test_plan |

---

*更新于 2026-03-25*
