# 迁移指南

本文档详细说明记忆系统的版本迁移策略和操作指南。

---

## 版本管理

### 版本号规则

采用语义化版本（Semantic Versioning）：`MAJOR.MINOR.PATCH`

- **MAJOR**：不兼容的架构变更
- **MINOR**：向后兼容的功能新增
- **PATCH**：向后兼容的问题修复

### 版本文件

`.memory-version` 存储当前记忆系统版本：

```
2.0.0
```

---

## 迁移类型

| 类型 | 触发条件 | 风险等级 | 备份策略 |
|------|----------|----------|----------|
| 全新安装 | 无现有系统 | 无 | 不需要 |
| 增量更新 | PATCH/MINOR 版本升级 | 低 | 自动备份 |
| 结构调整 | MAJOR 版本升级 | 中 | 强制备份 |
| 遗留迁移 | 无版本文件的旧系统 | 中 | 强制备份 |

---

## 迁移流程

### 1. 检测阶段

```
检查 .memory-version 文件
↓
存在 → 读取版本号
不存在 → 检测遗留系统标志
↓
分析当前结构
↓
确定迁移类型
```

### 2. 分析阶段

生成迁移报告，包含：

- 当前版本信息
- 目标版本信息
- 变更清单
- 风险评估
- 预计耗时

### 3. 备份阶段

**必须执行的备份操作**：

```bash
# 创建带时间戳的备份目录
backup_dir=".memory-backup/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$backup_dir"

# 备份所有记忆相关文件
cp -r memory/ "$backup_dir/" 2>/dev/null || true
cp -r .context/ "$backup_dir/" 2>/dev/null || true
cp CLAUDE.md "$backup_dir/" 2>/dev/null || true
cp AGENT.md "$backup_dir/" 2>/dev/null || true
cp MEMORY.md "$backup_dir/" 2>/dev/null || true
cp .memory-version "$backup_dir/" 2>/dev/null || true
```

**备份清单文件** (`BACKUP_MANIFEST.md`)：

```markdown
# Memory System Backup

**Backup Time**: 2024-01-15 14:30:00
**Original Version**: 1.5.0
**Template Tier**: standard

## Backed Up Files
- CLAUDE.md
- MEMORY.md
- memory/
- .context/

## Restoration
To restore this backup:
./scripts/migrate.sh rollback --backup-dir .memory-backup/20240115_143000
```

### 4. 迁移阶段

根据版本差异执行对应操作：

#### 1.0.x → 2.0.0 迁移

**变更内容**：
- 新增 `.memory-version` 版本文件
- 新增标准级模板（claude-standard.md）
- 优化记忆协议结构
- 新增 AI 协作行为准则

**操作步骤**：
1. 创建 `.memory-version` 文件
2. 检查 CLAUDE.md 结构，必要时更新
3. 保留所有自定义内容
4. 更新记忆协议（如用户同意）

#### 1.5.x → 2.0.0 迁移

**变更内容**：
- 新增 `.memory-version` 版本文件
- 新增模板索引表

**操作步骤**：
1. 创建 `.memory-version` 文件
2. 验证现有文件完整性

### 5. 验证阶段

迁移完成后验证：

- [ ] `.memory-version` 文件存在且版本正确
- [ ] 所有记忆文件存在
- [ ] 自定义内容保留
- [ ] 目录结构正确

---

## 回滚操作

### 手动回滚

```bash
# 从备份恢复
./scripts/migrate.sh rollback --backup-dir .memory-backup/20240115_143000
```

### 回滚后验证

1. 检查版本号是否恢复
2. 验证文件内容完整性
3. 测试记忆系统功能

---

## 迁移历史

每次迁移都会记录到 `.memory-history.log`：

```
2024-01-15 14:30:00: Migrated from 1.5.0 to 2.0.0 (backup: .memory-backup/20240115_143000)
2024-01-20 10:00:00: Rolled back from backup: .memory-backup/20240115_143000
```

---

## 最佳实践

### 迁移前

1. **提交当前变更** - 确保 git 仓库干净
2. **备份重要数据** - 即使有自动备份
3. **阅读变更日志** - 了解新版本变化

### 迁移中

1. **不要中断** - 让脚本完整执行
2. **记录错误** - 如有问题记录错误信息

### 迁移后

1. **验证功能** - 测试记忆系统正常工作
2. **清理备份** - 定期清理旧备份（保留最近 3 个）
3. **提交变更** - 提交更新后的文件

---

## 故障排除

### 迁移失败

**症状**：脚本报错退出

**解决方案**：
1. 检查错误日志
2. 使用 `--dry-run` 预览
3. 手动从备份恢复

### 版本不兼容

**症状**：提示版本太旧无法迁移

**解决方案**：
1. 查看文档寻找中间版本
2. 联系支持获取迁移脚本

### 备份损坏

**症状**：备份目录不完整

**解决方案**：
1. 检查 BACKUP_MANIFEST.md
2. 使用 git 恢复
3. 从其他备份源恢复