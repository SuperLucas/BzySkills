---
name: Xman-memory-init
version: 2.0.0
description: |
  在当前目录下初始化或升级记忆系统，让 AI 记住你的项目和偏好。

  触发场景：用户想要建立项目记忆系统、让 AI 记住项目上下文、初始化 AI 工作环境、创建或升级 CLAUDE.md/MEMORY.md、迁移记忆系统版本。

  触发短语包括："初始化记忆"、"搭建记忆"、"memory init"、"让Claude记住这个项目"、"建立记忆系统"、"设置项目上下文"、"升级记忆系统"、"迁移记忆版本"、"/Xman-memory-init"、"xman init"。

  即使没有明确说出这些短语，只要用户表达类似意图，也应主动建议使用此 skill。
---

# Xman 记忆系统初始化

让 AI 真正记住你、记住你的项目、记住你每天的进步。

## 版本信息

- **当前版本**：2.0.0
- **最低兼容版本**：1.0.0
- **版本文件**：`.memory-version`

---

## 设计哲学

记忆系统遵循三个核心原则：

**1. 策略哲学 > 具体指令**
- 不指定"怎么做"，而是校准"怎么思考"
- 记忆生命周期：写入 → 检索 → 蒸馏 → 归档

**2. 最小完备工具集**
- 长期记忆（MEMORY.md）— 稳定的核心信息
- 每日记忆（memory/YYYY-MM-DD.md）— 过程记录
- 可选：任务记忆、工作日志、决策归档

**3. 必要的事实说明**
- 记忆协议固定不变
- 项目根目录优先
- 超过限制主动精简

---

## 工作流程

### 第0步：检查现有版本

用 Glob 工具检查当前目录下是否存在：
- `.memory-version` — 版本文件
- CLAUDE.md / AGENT.md
- MEMORY.md
- memory/ 目录
- .context/ 目录

**版本检测逻辑**：

```
if .memory-version 存在:
    读取当前版本号
    if 版本 < 当前最新版本:
        进入迁移流程
    else:
        告知"已是最新版本"
elif 存在部分记忆文件但无版本文件:
    进入迁移流程（从旧版本升级）
else:
    进入全新初始化流程
```

---

### 版本迁移流程

当检测到需要迁移时，执行以下步骤：

#### 1. 分析现有系统

扫描现有文件，确定：
- 当前模板层次（轻量级/标准级/企业级）
- 已有的自定义内容
- 潜在冲突点

#### 2. 生成迁移报告

向用户展示：
```
检测到记忆系统版本：[当前版本]
可升级到：[目标版本]

变更内容：
+ 新增文件：[列表]
~ 修改文件：[列表]
- 废弃文件：[列表]
⚠ 潜在冲突：[列表]

迁移风险评估：[低/中/高]
```

#### 3. 用户确认

用 AskUserQuestion 询问：
```
是否继续迁移？
选项：
- 完整迁移（自动备份 + 执行迁移）
- 仅备份（只备份，不迁移）
- 查看详情（展示完整变更日志）
- 取消
```

#### 4. 自动备份

执行备份：
```bash
# 创建备份目录
backup_dir=".memory-backup/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$backup_dir"

# 备份所有记忆相关文件
cp -r memory/ "$backup_dir/" 2>/dev/null
cp -r .context/ "$backup_dir/" 2>/dev/null
cp CLAUDE.md "$backup_dir/" 2>/dev/null
cp AGENT.md "$backup_dir/" 2>/dev/null
cp MEMORY.md "$backup_dir/" 2>/dev/null
cp .memory-version "$backup_dir/" 2>/dev/null

# 创建备份清单
echo "备份时间: $(date)" > "$backup_dir/BACKUP_MANIFEST.md"
echo "原版本: $current_version" >> "$backup_dir/BACKUP_MANIFEST.md"
echo "备份文件列表:" >> "$backup_dir/BACKUP_MANIFEST.md"
ls -la "$backup_dir" >> "$backup_dir/BACKUP_MANIFEST.md"
```

#### 5. 执行迁移

根据版本差异执行对应的迁移脚本。详见 `scripts/migrate.sh`。

#### 6. 验证迁移

迁移完成后验证：
- 所有文件是否正确生成
- 自定义内容是否保留
- 记忆协议是否正确

---

### 全新初始化流程

当没有现有记忆系统时：

#### 第1步：苏格拉底式追问

用 AskUserQuestion 工具依次询问：

**问题1：使用场景**
```
你打算用这个目录做什么？
```
选项：
- 日常工作/个人知识管理 → 轻量级模板
- 软件项目开发 → 继续问问题2
- 内容创作/写作 → 创作模板
- 其他（用户自定义） → 通用模板

**[如果是项目开发] 问题2：项目规模**
```
项目规模和复杂度如何？
```
选项：
- 个人小项目/学习项目 → 项目精简模板
- 中型项目（2-5人协作）→ 项目标准模板
- 企业级/复杂项目 → 项目完整模板

**[如果是中型及以上] 问题3：高级功能**（可多选）
```
需要哪些高级功能？
```
选项：任务追踪 / 工作日志 / 技能矩阵集成 / 决策归档 / 环境配置管理

#### 第2步：收集人设信息

**问题4-7**：用户角色、主要用途、对话风格、AI协作模式

详见 `references/questionnaire.md`。

#### 第3步：生成文件

根据用户选择，读取对应模板并生成文件。

#### 第4步：创建版本文件

```bash
echo "2.0.0" > .memory-version
```

#### 第5步：询问 AGENT.md

用 AskUserQuestion 询问用户是否需要创建 AGENT.md：

```
是否需要创建 AGENT.md 文件？

AGENT.md 用于存放给 AI Agent 的额外指令，与 CLAUDE.md 分离，适合：
- 团队协作时区分人类指令和 Agent 指令
- 存放自动化脚本的行为约束
- 记录 Agent 特定的配置和偏好

选项：
- 是，创建 AGENT.md
- 否，跳过此步骤
```

如果用户选择创建，生成一个基础 AGENT.md 文件，内容包含：
- Agent 行为约束
- 自动化任务规则
- 与 CLAUDE.md 的关联说明

#### 第6步：确认完成

向用户展示生成的文件清单：

```
✅ 记忆系统初始化完成！

已创建文件：
- CLAUDE.md        # 人设 + 记忆协议
- MEMORY.md       # 长期记忆
- memory/         # 每日记忆目录
- .memory-version # 版本：2.0.0
[可选文件列表...]

下一步：
1. 编辑 CLAUDE.md 调整人设和偏好
2. 在 MEMORY.md 中添加项目背景
3. 开始使用，说"记住这个"来记录重要信息
```

---

## 模板层次概览

| 层次 | 适用场景 | 文件结构 |
|------|----------|----------|
| 轻量级 | 个人项目/知识管理 | CLAUDE.md + MEMORY.md + memory/ |
| 标准级 | 中型项目(2-5人) | + .context/active-task.md + work-log.md |
| 企业级 | 复杂项目/多团队 | + project-context.md + environment.md + archive/decisions/ |

详细模板见 `references/template-guide.md`。

---

## 迁移脚本

迁移脚本位于 `scripts/migrate.sh`，支持以下功能：

### 命令用法

```bash
# 检查当前版本和可用更新
./scripts/migrate.sh check

# 执行迁移（自动备份）
./scripts/migrate.sh upgrade [--backup-dir PATH]

# 仅备份不迁移
./scripts/migrate.sh backup [--backup-dir PATH]

# 回滚到指定版本
./scripts/migrate.sh rollback --backup-dir PATH

# 查看迁移历史
./scripts/migrate.sh history
```

### 迁移版本映射

| 原版本 | 目标版本 | 迁移类型 | 风险等级 |
|--------|----------|----------|----------|
| 1.0.x | 2.0.0 | 结构调整 | 中 |
| 1.5.x | 2.0.0 | 增量更新 | 低 |
| 2.0.0 | 2.0.0 | 无需迁移 | - |

详见 `references/migration-guide.md`。

---

## 模板文件索引

| 文件 | 用途 | 使用场景 |
|------|------|----------|
| templates/claude-light.md | 轻量级CLAUDE.md | 个人项目 |
| templates/claude-standard.md | 标准级CLAUDE.md | 中型项目 |
| templates/claude-enterprise.md | 企业级CLAUDE.md | 企业项目 |
| templates/memory.md | MEMORY.md | 所有层次 |
| templates/memory-enterprise.md | 企业级MEMORY.md | 企业项目 |
| templates/active-task.md | 任务快照 | 标准级+ |
| templates/work-log.md | 工作日志 | 标准级+ |
| templates/environment.md | 环境配置 | 企业级 |
| templates/decision-record.md | 决策归档 | 企业级 |
| templates/daily.md | 每日记忆 | 所有层次 |
| templates/memory-version.md | 版本文件模板 | 所有层次 |
| references/ai-collaboration-guidelines.md | AI协作准则 | 选择"平等创作伙伴"时 |

---

## 异常处理

### 权限不足
- 告知用户当前目录无写权限
- 建议切换到有权限的目录，或使用 `sudo`（Linux/Mac）

### 用户中途取消
- 保留已创建的文件
- 备份文件不会删除
- 告知用户可以重新运行继续

### 迁移失败
- 自动回滚到备份
- 记录错误日志到 `.memory-backup/migration-error.log`
- 提供手动修复指引

### 备份目录已存在
- 自动创建新的备份目录（追加时间戳）
- 不会覆盖已有备份

### 版本不兼容
- 告知用户具体不兼容原因
- 提供手动迁移指南
- 建议联系支持

---

## 核心原则

1. **记忆协议固定** — 人设和风格可个性化，但记忆协议不要改
2. **不破坏已有内容** — 已有文件默认不覆盖，迁移时保留自定义内容
3. **项目根目录优先** — 所有文件放在项目根目录，便于 git 管理和团队共享
4. **安全第一** — 任何迁移操作前必须备份，失败时自动回滚
5. **版本可追溯** — 每次迁移都记录日志，支持回滚到任意版本

---

## 项目自动扫描

当用户选择"已有项目"时，扫描以下内容：

1. **README.md** — 提取项目简介
2. **package.json / pyproject.toml / Cargo.toml** — 提取技术栈
3. **目录结构** — 识别主要模块
4. **现有 CLAUDE.md** — 保留有用内容

自动生成项目简介（2-3句话），让用户确认或修改。