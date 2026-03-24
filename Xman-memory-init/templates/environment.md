# 开发环境配置速查

> 本文件供 AI 助手在每次新对话启动时快速加载项目上下文。

## 项目基础信息
- **项目名称**：{{PROJECT_NAME}}
- **项目路径**：{{PROJECT_PATH}}
- **操作系统**：{{OS}}
- **Shell 环境**：{{SHELL}}
- **IDE**：{{IDE}}
- **语言首选**：{{LANGUAGE}}

## 技术栈与版本要求
| 组件 | 版本要求 | 说明 |
|------|----------|------|
{{TECH_VERSIONS}}

## 目录结构速查
```
{{PROJECT_NAME}}/
{{DIRECTORY_STRUCTURE}}
```

## 关键命令速查
```bash
# 安装依赖
{{INSTALL_COMMAND}}

# 启动开发服务
{{DEV_COMMAND}}

# 运行测试
{{TEST_COMMAND}}

# 构建项目
{{BUILD_COMMAND}}

{{OTHER_COMMANDS}}
```

## 环境变量配置
在 `.env.local` 中设置：
```
{{ENV_VARS}}
```

## AI 启动检查清单
1. 读取 `MEMORY.md` 获取核心共识
2. 读取 `.context/project-context.md` 获取项目上下文
3. 读取 `.context/active-task.md` 获取当前任务
4. 读取 `environment.md` 获取环境配置
5. 确认当前 Phase 和 Sprint