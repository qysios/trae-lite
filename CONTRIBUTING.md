# 贡献指南

1. Fork → 新建分支（`feat/xxx` 或 `fix/xxx`）
2. 提交前跑 `flutter analyze` 和 `flutter test`，保持零告警
3. PR 描述写清楚：改了什么、为什么、怎么测的
4. 新功能请补对应 `test/` 用例
5. UI 相关改动附截图

提交信息用 conventional commits 风格：`feat: 支持语音输入`、`fix: SSE 解析丢最后一行`。

插件与主题投稿：把插件 `manifest.json` 或主题包发 PR 到 `assets/` 对应目录即可。
