---
description: {{PROJECT_NAME}} 项目开发规范，指导 AI 助手和开发者在本项目中的行为准则
---

# {{PROJECT_NAME}} Workspace Rules

## 1. 项目上下文加载（启动流程）

每次新对话启动时，**必须**按以下顺序加载上下文：

```
步骤1 → MEMORY.md（核心共识）
步骤2 → .context/project-context.md（项目上下文）
步骤3 → .context/active-task.md（当前任务快照）
步骤4 → .context/environment.md（环境配置速查）
步骤5 → 根据任务类型，加载对应的 Skill（见 §2 调用矩阵）
```

---

## 2. Skills 清单与调用规约

### 2.1 Skills 分类总表

{{SKILLS_TABLE}}

> **Skill** = 含 `SKILL.md` 的知识指南；**Plugin** = 含 `.claude-plugin/` 的可执行插件工具。

---

### 2.2 开发流程 × Skill 调用矩阵

**开发前必读**：根据当前要执行的开发任务类型，在动手编码前先加载对应 Skill 的 SKILL.md。

{{SKILL_MATRIX}}

---

### 2.3 Skill 调用标准操作流程 (SOP)

每次开发任务开始时，按以下顺序执行：

```
1. 加载记忆文件（§1 上下文加载）
2. 确认当前 Task 属于哪个开发流程（查 §2.2 矩阵）
3. 读取该流程对应 Skill 的 SKILL.md
4. 按 Skill 指引的模式编写代码
5. 完成后按 §6 记忆系统规范更新记忆文件
```

> **原则**：Skill 是参考指南而非死板模板。

---

## 3. 语言规范

- **所有**面向用户的输出使用**简体中文**
- **代码**中的变量名、函数名、类名使用**英文驼峰命名**
- **代码注释**使用简体中文（关键技术术语保留英文）
- **Git 提交信息**使用中文，格式：`feat(模块): 描述` / `fix(模块): 描述`

---

## 4. 代码规范

### 文件与目录
- 代码文件使用 **kebab-case** 命名
- 代码目录按模块拆分，严禁跨模块直接引用内部实现
- 模块间通信必须通过明确定义的接口

### {{LANGUAGE}} 规范
{{LANGUAGE_RULES}}

### 测试
- 每个模块必须有对应的单元测试文件
- 关键业务逻辑测试覆盖率 > 80%
- E2E 测试使用 {{TEST_FRAMEWORK}}

---

## 5. 模块边界约束

{{MODULE_DIAGRAM}}

---

## 6. 记忆系统维护规范

### 每次会话结束时
1. 更新 `.context/active-task.md`（覆写为最新状态）
2. 追加 `.context/work-log.md`（当日变更摘要）
3. 在 `memory/YYYY-MM-DD.md` 创建/更新每日记忆

### 重大决策变更时
1. 更新 `MEMORY.md`（新增共识条目）
2. 追加 `.context/archive/decisions/`（记录决策演变路径）

---

## 7. Git 工作流

- 主分支：`main`（受保护，需 PR 合并）
- 开发分支命名：`feat/模块名-功能描述`
- 每个 PR 必须关联对应的 Task 条目

---

## 8. PRD 对照检查

编写任何功能代码前，**必须**先确认：
1. 该功能属于哪个 PRD 模块
2. 是否在当前 Phase 的 Sprint 计划中
3. 是否有特殊架构要求

---

## 9. 记忆协议

### 长期记忆（MEMORY.md）
- 存放稳定的核心信息：技术栈、架构决策、团队共识
- 每次对话自动加载，始终在上下文中
- 超过 200 行时主动提议精简

### 项目上下文（.context/project-context.md）
- 项目目标与定位
- 核心架构设计
- 模块职责划分
- 技术债务追踪

### 当前任务（.context/active-task.md）
- 当前阶段与 Phase
- 待办任务清单
- 已完成的里程碑
- 风险与阻塞项

### 每日记忆（memory/YYYY-MM-DD.md）
- 当日工作要点
- 决策与结论
- 待办与下一步
- 遇到的问题与解决方案

### 决策归档（.context/archive/decisions/）
- 决策编号
- 决策内容
- 背景与原因
- 影响范围
- 演变历史

## 工作流（完整版）
1. 对话开始 → 读 MEMORY.md → project-context.md → active-task.md → environment.md → 今日记忆
2. 开发过程 → 更新 active-task.md
3. 对话结束 → 写入 work-log.md + 每日记忆
4. 重大决策 → 同步更新 MEMORY.md + 创建决策归档
5. 每日记忆超过 7 天 → 提议蒸馏

## 补充规则
- 记忆以本项目根目录下的文件为准
- 忽略 ~/.claude/ 下的 auto-memory
- 经验沉淀存放在 memory/experiences/