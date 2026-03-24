# 模板使用指南

本文档详细介绍各层次模板的结构和使用方法。

---

## 层次1：轻量级模板

**适用场景**：日常工作、个人知识管理、个人小项目

**文件结构**：
```
├── CLAUDE.md      # 人设 + 记忆协议
├── MEMORY.md      # 长期记忆
└── memory/        # 每日记忆
```

**生成步骤**：
1. 读取 `templates/claude-light.md`
2. 替换占位符：
   - `{{PROJECT_DESCRIPTION}}` — 用户描述或自动扫描
   - `{{PERSONA}}` — 根据问题4用户角色生成
   - `{{DIALOGUE_STYLE}}` — 根据问题6对话风格生成
   - `{{AI_COLLABORATION_GUIDELINES}}` — 如果选择"平等创作伙伴"，读取 `references/ai-collaboration-guidelines.md`；否则删除此占位符
3. 读取 `templates/memory.md`，替换占位符
4. 创建 `memory/` 目录
5. 创建今日记忆文件

---

## 层次2：项目标准模板

**适用场景**：中型软件项目开发（2-5人协作）

**文件结构**：
```
├── CLAUDE.md          # 人设 + 记忆协议 + 技术栈
├── MEMORY.md          # 长期记忆（核心共识）
├── .context/
│   ├── active-task.md # 当前任务快照
│   └── work-log.md    # 工作日志
└── memory/            # 每日记忆
```

**生成步骤**：
1. 读取 `templates/claude-standard.md`
2. 替换占位符：
   - `{{PROJECT_NAME}}` — 项目名称
   - `{{PROJECT_DESCRIPTION}}` — 项目描述
   - `{{PERSONA}}` — 用户角色
   - `{{DIALOGUE_STYLE}}` — 对话风格
   - `{{TECH_STACK}}` — 技术栈表格
   - `{{MODULE_BOUNDARY}}` — 模块边界说明
   - `{{AI_COLLABORATION_GUIDELINES}}` — AI协作准则（如需要）
3. 读取 `templates/memory.md`
4. 读取 `templates/active-task.md`
5. 读取 `templates/work-log.md`
6. 创建目录结构

---

## 层次3：项目完整模板（企业级）

**适用场景**：企业级/复杂项目、多团队协作

**文件结构**：
```
├── CLAUDE.md              # Workspace Rules（完整开发规范）
├── MEMORY.md              # 长期记忆（单一真相源）
├── .context/
│   ├── project-context.md # 项目核心共识
│   ├── active-task.md     # 当前任务快照
│   ├── work-log.md        # 工作日志
│   ├── environment.md     # 环境配置速查
│   └── archive/
│       └── decisions/     # 决策演变归档
└── memory/                # 每日记忆
```

**生成步骤**：
1. 读取 `templates/claude-enterprise.md`
2. 替换所有占位符（详见模板文件）
3. 读取 `templates/memory-enterprise.md`
4. 读取 `templates/active-task.md`
5. 读取 `templates/work-log.md`
6. 读取 `templates/environment.md`
7. 创建 `.context/archive/decisions/` 目录
8. 可选：创建初始决策记录 `templates/decision-record.md`

---

## 占位符说明

### 通用占位符

| 占位符 | 来源 | 说明 |
|--------|------|------|
| `{{PROJECT_NAME}}` | 用户输入/目录名 | 项目名称 |
| `{{PROJECT_DESCRIPTION}}` | 用户输入/README扫描 | 项目简介（2-3句话）|
| `{{PERSONA}}` | 问题4 | 用户角色描述 |
| `{{DIALOGUE_STYLE}}` | 问题6 | 对话风格规则（3-5条）|
| `{{AI_COLLABORATION_GUIDELINES}}` | 问题7 | AI协作准则（仅"平等创作伙伴"时填充）|

### 项目模板占位符

| 占位符 | 来源 | 说明 |
|--------|------|------|
| `{{TECH_STACK}}` | 用户输入/扫描 | 技术栈表格 |
| `{{MODULE_BOUNDARY}}` | 目录扫描 | 模块边界说明 |
| `{{LANGUAGE}}` | 扫描 | 主要编程语言 |
| `{{LANGUAGE_RULES}}` | 模板 | 语言特定规范 |
| `{{TEST_FRAMEWORK}}` | 扫描 | 测试框架 |
| `{{MODULE_DIAGRAM}}` | 目录结构 | 模块架构图 |
| `{{SKILLS_TABLE}}` | 扫描 | Skills 分类表 |
| `{{SKILL_MATRIX}}` | 模板 | Skill 调用矩阵 |

### 企业级占位符

| 占位符 | 来源 | 说明 |
|--------|------|------|
| `{{AI_COLLABORATION_SECTION}}` | 问题7 | AI协作准则章节（企业级模板专用）|

---

## AI 协作行为准则处理

当用户在问题7选择"平等创作伙伴"时：

1. 读取 `references/ai-collaboration-guidelines.md`
2. 对于轻量级/标准级模板：将内容插入 `{{AI_COLLABORATION_GUIDELINES}}` 位置
3. 对于企业级模板：将内容作为独立章节 `## 8. AI 协作行为准则` 插入到 `{{AI_COLLABORATION_SECTION}}` 位置

当用户选择其他选项时，直接删除这两个占位符。

---

## 人设生成规则

根据问题4（用户角色）生成：

| 角色 | 人设描述 |
|------|----------|
| 开发者 | 你是一位经验丰富的开发者，擅长代码设计和问题解决。 |
| 产品经理 | 你是一位产品经理，关注用户需求和产品价值。 |
| 设计师 | 你是一位设计师，注重视觉美感和用户体验。 |
| 运营/市场 | 你是一位运营/市场人员，关注数据分析和用户增长。 |
| 研究者/学生 | 你是一位研究者/学生，专注于学习和知识积累。 |
| 其他 | 根据用户输入自定义 |

---

## 对话风格生成规则

根据问题6（对话风格）生成：

| 风格 | 规则 |
|------|------|
| 简洁直接 | - 直接给出答案，少废话\n- 用列表而非长段落\n- 代码优先，解释在后 |
| 详细展开 | - 提供完整上下文\n- 解释每个决策原因\n- 考虑多种方案并对比 |
| 平衡型 | - 重要事项详细说明\n- 简单事项快速响应\n- 根据问题复杂度调整 |
| 让AI判断 | - AI 自行决定详细程度\n- 默认采用平衡型 |