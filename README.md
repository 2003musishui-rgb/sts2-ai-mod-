# 杀戮尖塔 2 · AI 联机队友

## 朋友加入联机（Windows，游戏 v0.111.1）

**已拿到房主的 `AiTeammate-联机版-0.111.1.zip`？直接从第 2 步开始。** 只加入朋友的房间，无需填写 API Key、设置代理或安装开发工具。

### 1. 获取联机版安装包

1. 登录有仓库权限的 GitHub 账号，点击 **[下载最新联机补丁 ZIP](https://github.com/2003musishui-rgb/sts2-ai-mod-/archive/refs/heads/main.zip)**。遇到 404 时请让房主确认仓库访问权限，或向房主要补丁工具压缩包。
2. 右键选择「全部解压」，打开包含 `make-mod.ps1` 和三个 `.delta` 文件的文件夹。双击 **生成安装包.cmd**。工具自动下载原版、应用补丁并核对文件，生成 **AiTeammate-联机版-0.111.1.zip**。它不会改动游戏目录。
3. 如果下载失败，可[手动下载作者的原版压缩包](https://github.com/YuWan886/STS2-AiTeammate/releases/download/v2.5.1/AiTeammate-v2.5.1.zip)，保留文件名 `AiTeammate-v2.5.1.zip`，放在脚本旁边再运行。原版压缩包和仓库 ZIP 都不能直接作为联机版安装。

### 2. 安装并进房

1. 和房主确认游戏都是 **v0.111.1**。在 Steam 订阅 [RitsuLib](https://steamcommunity.com/sharedfiles/filedetails/?id=3747602295)，等下载完成。房主测试用的是 0.6.21，联机前请核对双方的模组版本。
2. 关闭游戏。在 Steam 库右键《杀戮尖塔 2》→「管理」→「浏览本地文件」，打开 `mods` 文件夹，没有就新建。
3. 如果装过 AI 队友，先把旧的 `AiTeammate` 文件夹移到游戏目录外备份，并停用工坊同名模组。将联机版 ZIP 里的整个 **AiTeammate** 文件夹解压到 `mods`。
4. 检查目录应为 `mods\AiTeammate\AiTeammate.dll`，同级有 `AiTeammate.json`、`AiTeammate.pck`、`lib` 文件夹。不要多套一层文件夹。
5. 启动游戏，确认已加载 RitsuLib 和 AI 队友。**房主**在「设置 → 模组设置 → AI 队友 → AI 引擎」测试连接，创建多人房间并邀请朋友。**朋友**接受 Steam 邀请，选好角色。房主在选人界面添加 AI，大家准备后开局。

进不去房间时，先核对游戏版本、影响玩法的模组列表和本次联机包。原版与定制版都可能显示 v2.5.1，建议全员使用同一份安装包。当前版本只支持一个 AI 席位，双真人加 AI 仍待完整联机验证。

## 项目来源

基于一条鱼丸_ 的 [AI Teammate v2.5.1](https://github.com/YuWan886/STS2-AiTeammate/releases/tag/v2.5.1)（提交 `f79f26375de86c48d4bbad9d7d1a7059c6614a1c`）。上游源码包未附明确许可证，本私有仓库保存改动补丁和重建脚本。再次分发前需核对授权。

## 已实现
- 在「AI 引擎 → 模型预设」切换服务商，自动记住各自的昵称、人格选择、记忆选项、聊天与气泡、角色偏好及决策参数。每个服务商可另存一份快照。快照不复制记忆内容、密钥、接口地址、日志设置和外部连接配置。建议在战斗外切换。
- 左上角队友栏初始化后重新核对 AI 名牌，切换和恢复快照时刷新显示并同步昵称。
- 真人联机加入一个 AI 队友。保留职业选择、战斗协作、奖励和地图投票。
- 独立 Gemini 密钥、模型列表和手动模型 ID。使用本机 Clash 的 HTTP 代理 `127.0.0.1:7897`，需要该代理可用且允许游戏进程访问 Google。代理规则不随仓库安装。
- Gemini 思考强度统一为 `low`。战斗和非战斗决策默认上限分别为 5120 和 2560 Token，游戏内可调。
- 移除直播弹幕、MiniMax 语音、输入框和发送按钮。保留只读消息、折叠式决策说明和面板控制。

## 开发者从源码还原（普通玩家跳过）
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
