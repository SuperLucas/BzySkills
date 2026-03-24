# 项目简介
{{PROJECT_DESCRIPTION}}

# 人设
{{PERSONA}}

# 对话风格
{{DIALOGUE_STYLE}}

{{AI_COLLABORATION_GUIDELINES}}

# 技术栈速查
| 组件 | 版本 | 说明 |
|------|------|------|
{{TECH_STACK}}

# 模块边界约束
{{MODULE_BOUNDARY}}

# 记忆协议

## 长期记忆（MEMORY.md）
- 存放稳定的核心信息：项目背景、关键决策、个人偏好
- 每次对话自动加载，始终在上下文中
- 超过 150 行时主动提议精简

## 任务记忆
- 当前任务快照存放在 `.context/active-task.md`
- 每次开发前更新任务状态
- 完成后追加到 `work-log.md`

## 每日记忆（memory/YYYY-MM-DD.md）
- 存放当天对话产生的要点：结论、洞察、待办、决策
- 对话结束前问"这次有值得记住的吗？"
- 说"记住这个"时立刻写入

## 工作流
1. 对话开始 → 读 MEMORY.md + 今日记忆 + active-task.md
2. 开发过程 → 更新 active-task.md
3. 对话结束 → 写入 work-log.md + 每日记忆
4. 重大决策 → 同步更新 MEMORY.md

## 补充规则
- 记忆以本项目根目录下的文件为准
- 忽略 ~/.claude/ 下的 auto-memory
- 用户说"记住这个"时，立刻写入文件