# 项目规则

## 编译检查

每次修改代码文件（`.swift`）之后，必须运行以下命令验证编译通过，再结束任务：

```bash
xcodebuild -scheme pain-jail -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | grep -E "error:|BUILD" | head -20
```

- 如果输出包含 `error:`，必须修复所有错误后重新编译，直到输出 `BUILD SUCCEEDED` 为止。
- 不允许在编译失败的状态下结束任务或向用户汇报完成。

## UI 设计规范

所有 UI 必须做到视觉优美、交互有反馈感，具体要求：

**按钮动效**
- 所有可点击元素必须有按压反馈，使用 `scaleEffect` 缩小（0.92 左右）+ `brightness` 变暗，配合 `.spring()` 动画
- 禁止使用默认的 `.automatic` / `.borderless` buttonStyle，必须自定义或使用能体现按压感的样式

**视觉层次**
- 背景使用系统分层色（`secondarySystemBackground`、`tertiarySystemBackground`），避免纯白/纯黑
- 卡片统一使用圆角（`cornerRadius` ≥ 12）+ 细边框（`stroke` lineWidth 0.5）或投影（`shadow`）
- 重要操作按钮使用品牌色填充，次要操作使用描边样式

**动画**
- 列表增删使用 `withAnimation(.spring())` 过渡
- 页面内容出现时考虑淡入或位移动画
- 数据更新（如计数变化）使用数字滚动或高亮闪烁效果
- 按钮点击时，需要触动效果

**间距与排版**
- 内容区域统一 `padding(16)`，组件间距保持一致（8 / 12 / 20 的倍数）
- 文字层级清晰：标题 `.largeTitle`/`.title2`，正文 `.body`，辅助信息 `.caption` + `.secondary`
