# OpenGo

开源手机 AI 助手：Flutter 编写，仿 dsh-go 形态。一个 App 里装下**多模型对话、本地 Linux 环境、文件工作区、插件系统**，全部数据留在本机。

> GPL-3.0 开源，欢迎 Fork、二开、投稿主题包与插件。

## 功能

- **多模型对话**：OpenAI 兼容接口（OpenAI / DeepSeek / Moonshot / Ollama / one-api…）与 Anthropic 原生协议，SSE 流式输出，Markdown 渲染
- **会话管理**：本地持久化、历史记录、系统提示词、左滑删除
- **本地终端**：proot Ubuntu 环境（未装 proot 时自动回退宿主 shell），聊天页一键进入
- **文件工作区**：应用内文件浏览 / 编辑 / 删除，与终端环境共享目录
- **插件系统**：`manifest.json` 声明式插件，占用 chatMenu / inputCapsule / statusBar / panel 四类插槽
- **子代理**：任务派发到配置好的模型，独立运行并收集结果
- **主题包**：内置 6 套主题，`assets/themes/` 支持扩展

## 架构

```
lib/
├── core/          # 常量、主题系统
├── models/        # 消息 / 会话 / 供应商 / 插件清单 / 代理任务
├── services/
│   ├── llm/       # LLMClient 抽象 + OpenAI 兼容 + Anthropic + SSE 解析
│   ├── storage/   # 会话与设置持久化
│   ├── terminal/  # proot 环境桥
│   ├── file/      # 文件工作区
│   ├── plugin/    # 插件管理器
│   └── agent/     # 子代理编排
└── ui/            # 聊天 / 会话 / 设置 / 终端 / 文件 / 插件
```

## 编译

```bash
git clone https://github.com/yourname/opengo.git
cd opengo
flutter pub get
flutter run              # 连接设备直接跑
flutter build apk        # 出包
```

## 路线图

- [x] 流式对话 + 双协议
- [x] 本地会话存储与主题
- [x] proot 终端骨架
- [ ] 插件 JS 运行时（`main.js` 沙箱执行）
- [ ] 工具调用（function calling）与子代理工具访问
- [ ] 语音通话 / TTS 对话
- [ ] 主题包市场与插件市场

## 安全说明

API Key 仅存于设备本地存储（SharedPreferences），不会上传；请勿把含真实 Key 的配置提交进仓库。

## 协议

[GPL-3.0](LICENSE)。衍生作品须同样开源。
