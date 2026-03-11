# 项目规则

## 编译检查

每次修改代码文件（`.swift`）之后，必须运行以下命令验证编译通过，再结束任务：

```bash
xcodebuild -scheme pain-jail -destination 'platform=iOS Simulator,name=iPhone 16' build 2>&1 | grep -E "error:|BUILD" | head -20
```

- 如果输出包含 `error:`，必须修复所有错误后重新编译，直到输出 `BUILD SUCCEEDED` 为止。
- 不允许在编译失败的状态下结束任务或向用户汇报完成。
