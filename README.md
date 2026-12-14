# 杀戮尖塔 2 · AI 联机队友

基于一条鱼丸_ 的 [AI Teammate v2.5.1](https://github.com/YuWan886/STS2-AiTeammate/releases/tag/v2.5.1)（提交 `f79f26375de86c48d4bbad9d7d1a7059c6614a1c`）。上游源码包未附明确许可证，本私有仓库保存改动补丁和重建脚本。再次分发前需核对授权。

## 已实现
- 在「AI 引擎 → 模型预设」切换服务商，自动记住各自的昵称、人格选择、记忆选项、聊天与气泡、角色偏好及决策参数。每个服务商可另存一份快照。快照不复制记忆内容、密钥、接口地址、日志设置和外部连接配置。建议在战斗外切换。
- 左上角队友栏初始化后重新核对 AI 名牌，切换和恢复快照时刷新显示并同步昵称。
- 真人联机加入一个 AI 队友。保留职业选择、战斗协作、奖励和地图投票。
- 独立 Gemini 密钥、模型列表和手动模型 ID。使用本机 Clash 的 HTTP 代理 `127.0.0.1:7897`，需要该代理可用且允许游戏进程访问 Google。代理规则不随仓库安装。
- Gemini 思考强度统一为 `low`。战斗和非战斗决策默认上限分别为 5120 和 2560 Token，游戏内可调。
- 移除直播弹幕、MiniMax 语音、输入框和发送按钮。保留只读消息、折叠式决策说明和面板控制。

## 在 Windows 还原
本机验证环境为 PowerShell 7.6、Python 3.13、Git、游戏 v0.111.1 和 RitsuLib 0.6.21。使用自带 Roslyn 的 PowerShell。请在仓库根目录执行，将两个路径替换为实际目录。

```powershell
python prepare.py
pwsh -NoProfile -File build.ps1 -GameDir 'D:\steam\steamapps\common\Slay the Spire 2' -RitsuDir 'D:\steam\steamapps\workshop\content\2868840\3747602295'
pwsh -NoProfile -File test.ps1
pwsh -NoProfile -File package.ps1
```

准备脚本下载并校验上游源码及两个 NuGet 包，跳过 Live 和 Voice，再应用 changes.patch。也可预先放置 src.zip、mono.cecil.0.11.6.zip 和 godot.sourcegenerators.4.5.1.zip。重建前先备份并更名已有 work 目录。开发时请将 work 中的修改同步到补丁，work 不进 Git。

打包前另从上方发布页下载原版 AiTeammate-v2.5.1.zip 到仓库根目录。关闭游戏，备份原有模组目录，把 work/package/AiTeammate 放入游戏 mods 目录。仅 0.111.1 变体包含本次修改。密钥在游戏内填写，切勿提交设置或通信日志。

## 验证边界
模拟测试不使用真实密钥。精简版最近一次本机日志记录两个战斗回合、卡牌入库及地图投票，未见决策回退。尚未验证完整通关、多真人长期同步或其他游戏版本。标准 MCP 和多个独立 AI 席位仍待开发。

已知限制包括底层 HTTP 客户端 30 秒超时，以及兼容接口缺少响应字段时可能触发备用逻辑。
