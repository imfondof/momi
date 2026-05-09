# 魔米 (MoMi)

专为小米 MiMo 大模型打造的客户端，支持多模型切换、流式对话、语音朗读，数据本地存储，注重隐私与离线体验。

## 功能特性

### 对话

- 流式输出（SSE streaming），支持中途停止生成
- 多模型切换：`mimo-v2.5-pro` / `mimo-v2.5` / `mimo-v2-flash` / `mimo-v2-omni`
- Thinking 模式开关，控制模型推理过程
- 消息复制、对话历史本地持久化

### 安全

- API Key 本地加密存储
- 启动时自动校验 Key 有效性

## 技术栈

- **框架**：Flutter 3.8+
- **状态管理**：flutter_bloc
- **本地存储**：Drift (SQLite) + Hive (设置) + flutter_secure_storage (密钥)
- **网络**：Dio，支持 OpenAI 兼容 / Anthropic 兼容双后端
- **其他**：freezed、just_audio、gpt_markdown
