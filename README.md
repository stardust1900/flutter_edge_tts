# Edge TTS 在线配音（Flutter 版）

基于 Flutter 与 [`dart_edge_tts`](https://gitee.com/wangyidao/dart-edge-tts) 实现的独立 Edge TTS 文字转语音客户端。仅保留原网站与 Edge TTS 相关的完整能力，移除了 Google TTS 与广告等功能。

## 功能

- 文本输入：最长 5000 字、实时字数统计、超过 1000 字提示、一键清空
- 语音筛选：语言、性别、发音人三级联动，支持按名称/ShortName 搜索发音人
- 参数调节：语速、音量（-100% ~ +100%）与音调（-50Hz ~ +50Hz）滑块
- 自动语言识别：本地脚本判断中文/日文/韩文/英文，自动切换语言下拉
- 合成与播放：生成并试听、播放、暂停、停止、重新播放、进度显示
- 结果保存：下载 MP3（移动端保存到文档目录，桌面端支持另存为）与系统分享
- 状态反馈：加载语音、准备合成、合成进度、播放状态、错误提示与重试
- 中英界面：标题、标签、按钮、状态与错误信息均随界面语言切换
- 自愿打赏：点击生成时按概率随机弹出微信收款码，不阻断合成与试听
- 响应式布局：桌面双栏、移动单栏，深色玻璃拟态视觉风格

## 界面结构

- **Android**：主屏只保留文本输入、生成、下载/分享与试听播放器；左侧抽屉收纳语音选择、参数配置与中英界面切换；不显示任务状态面板与停止按钮。
- **Windows / 桌面端**：保持双栏工作流、副标题、任务状态与页脚，仅移除停止按钮。

## 收款码

- 收款码图片：`assets/wechat-pay.jpg`，替换该文件即可更新。
- 随机弹出概率：`lib/widgets/donation_dialog.dart` 中的 `kDonationPromptProbability`，默认 `0.25`（25%）。
- 弹窗不阻断合成：点击生成后正常开始合成，弹窗可随时关闭。

## 技术栈

- Flutter / Dart 3.14+
- `dart_edge_tts`（Gitee Git 依赖，`ref: master`）：调用 Microsoft Edge 在线 TTS
- `just_audio` + `just_audio_windows` / `just_audio_linux`：音频播放与进度控制（Windows/Linux 需额外平台实现）
- `path_provider` / `file_picker` / `share_plus`：MP3 保存与分享
- `shared_preferences`：界面语言、参数、上次语音选择与语音列表缓存时间

架构分层：

```text
UI Widgets -> HomeController -> EdgeTtsRepository / AudioController / FileService
                         \-> PreferencesService / LanguageDetector / TextFormatter
```

## 本地运行

```bash
flutter pub get
flutter run
```

分析与测试：

```bash
flutter analyze
flutter test
```

## 语音列表

内置 `assets/voices.json` 用于首屏即时展示（从原网站语音清单精简而来）。应用启动后会异步调用 `listVoices()` 刷新，缓存 7 天；刷新失败时保留内置列表并提示用户，不影响合成。

如需更新内置列表，可从 `dart_edge_tts` 的 `listVoices()` 输出重新生成该文件，字段格式：

```json
{
  "voices": [
    {
      "shortName": "zh-CN-XiaoxiaoNeural",
      "friendlyName": "Microsoft Xiaoxiao Online (Natural) - Chinese (Mainland)",
      "gender": "Female",
      "locale": "zh-CN",
      "language": "zh"
    }
  ]
}
```

## 应用图标与国旗资源

- Windows 窗口图标与 Android launcher 图标均由原网站 `favicon.svg` 的渐变音频图形生成，已替换 Flutter 默认图标。需要更新时运行：
  ```bash
  python scripts/build_app_icon.py
  ```
  输出文件：
  - `windows/runner/resources/app_icon.ico`（16/32/48/64/128/256 多尺寸）
  - `android/app/src/main/res/mipmap-*/ic_launcher.png`（48/72/96/144/192）
  支持 `--windows-only` / `--android-only` 仅生成其中一种。
- 语言下拉的国旗使用内置 PNG（不使用 emoji，避免 Windows 显示为字母）。需要刷新时运行：
  ```bash
  python scripts/download_flags.py
  ```
  脚本从 `assets/voices.json` 派生国家码并下载到 `assets/flags/`；语言名与国旗映射见 `lib/utils/language_display.dart`，与 edge-tts 网站保持一致。

## 平台说明

- 支持 Android / iOS / Windows / macOS / Linux 的响应式布局与音频播放。
- **Flutter Web 不在支持范围内**：`dart_edge_tts` 使用 `dart:io` 的 HTTP 与 WebSocket，无法在 Web 目标直接运行。
- 需要联网访问 Microsoft Edge TTS 服务；若服务返回 403 或网络不可达，界面会显示友好错误，输入与参数会保留以便重试。

## 目录结构

```text
lib/
├── main.dart                  应用入口
├── app.dart                   MaterialApp 主题与配置
├── controllers/               首页状态与业务动作
├── core/                      常量
├── l10n/                      中英文案
├── models/                    语音、请求、状态模型
├── services/                  TTS、播放、文件、偏好服务
├── utils/                     语言检测与格式化
├── screens/                   响应式主页
└── widgets/                   功能卡片
assets/voices.json             内置语音清单
test/                          widget 与单元测试
```
