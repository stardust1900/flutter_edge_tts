/// 轻量中英文文案表, 覆盖页面所有可见文本。
class AppStrings {
  const AppStrings(this.isZh);

  final bool isZh;

  String get appTitle => isZh ? 'Edge TTS 在线配音' : 'Edge TTS Online';
  String get subtitle => isZh
      ? '免费文字转语音 · 多语言发音人 · 在线试听与 MP3 下载'
      : 'Free text-to-speech · multilingual voices · preview & MP3 download';
  String get footer => isZh
      ? '文字转语音客户端 v1.0 · 由 Microsoft Edge 在线语音驱动'
      : 'Text-to-speech client v1.0 · Powered by Microsoft Edge online voices';

  String get inputLabel => isZh ? '输入文本' : 'Input Text';
  String get inputHint => isZh
      ? '在此粘贴或输入要转为语音的文字……最多 5000 字。'
      : 'Paste or type text to convert into speech… Max 5000 characters.';
  String get clear => isZh ? '清空' : 'Clear';
  String get characters => isZh ? '字' : 'chars';
  String get longTextHint => isZh
      ? '文本较长, 将自动分句合成（不影响使用）'
      : 'Long text: it will be split into sentences automatically.';

  String get voiceSection => isZh ? '语音选择' : 'Voice';
  String get languageLabel => isZh ? '语言' : 'Language';
  String get genderLabel => isZh ? '性别' : 'Gender';
  String get voiceLabel => isZh ? '发音人' : 'Voice';
  String get genderAll => isZh ? '全部' : 'All';
  String get genderFemale => isZh ? '女声' : 'Female';
  String get genderMale => isZh ? '男声' : 'Male';
  String get voiceEmpty => isZh ? '（该条件下无可用发音人）' : '(No voice available)';
  String get searchVoice => isZh ? '搜索发音人…' : 'Search voices…';
  String get noMatchingVoice => isZh ? '没有匹配的发音人' : 'No matching voice';

  String get parameterSection => isZh ? '语音参数' : 'Voice Parameters';
  String get rateLabel => isZh ? '语速' : 'Rate';
  String get volumeLabel => isZh ? '音量' : 'Volume';
  String get pitchLabel => isZh ? '音调' : 'Pitch';
  String get reset => isZh ? '恢复默认' : 'Reset';

  String get generate => isZh ? '生成并试听' : 'Generate & Preview';
  String get generating => isZh ? '合成中…' : 'Synthesizing…';
  String get stop => isZh ? '停止' : 'Stop';
  String get download => isZh ? '下载 MP3' : 'Download MP3';
  String get share => isZh ? '分享' : 'Share';

  String get statusSection => isZh ? '任务状态' : 'Task Status';
  String get statusIdle => isZh ? '就绪, 输入文本后点击生成' : 'Ready. Enter text and generate.';
  String get statusLoadingVoices => isZh ? '正在加载语音列表…' : 'Loading voices…';
  String get statusPreparing => isZh ? '正在准备合成…' : 'Preparing synthesis…';
  String get statusSynthesizing => isZh ? '正在合成语音…' : 'Synthesizing speech…';
  String get statusPlaying => isZh ? '正在播放' : 'Playing';
  String get statusPaused => isZh ? '已暂停' : 'Paused';
  String get statusStopped => isZh ? '已停止' : 'Stopped';
  String get statusError => isZh ? '合成失败' : 'Synthesis failed';

  String get playerSection => isZh ? '在线试听' : 'Preview';
  String get play => isZh ? '播放' : 'Play';
  String get pause => isZh ? '暂停' : 'Pause';
  String get replay => isZh ? '重新播放' : 'Replay';

  String get errorEmptyText => isZh ? '请输入要合成的文本' : 'Please enter text to synthesize';
  String get errorNoVoice => isZh ? '请选择发音人' : 'Please select a voice';
  String get errorTextTooLong => isZh ? '文本最多 5000 字' : 'Text is limited to 5000 characters';
  String get errorSynthesis => isZh ? '合成失败' : 'Synthesis failed';
  String get errorEmptyAudio => isZh ? '合成结果为空, 请检查文本或发音人' : 'Empty result. Check text or voice.';
  String get errorNetwork => isZh ? '网络连接失败, 请检查网络后重试' : 'Network error. Check connection and retry.';
  String get errorForbidden => isZh ? 'Edge TTS 服务拒绝访问 (403), 请稍后重试' : 'Edge TTS access denied (403). Try again later.';
  String get errorTimeout => isZh ? '合成超时, 请缩短文本或重试' : 'Synthesis timed out. Shorten text or retry.';
  String get errorCanceled => isZh ? '已取消合成' : 'Synthesis canceled';
  String get errorSave => isZh ? '保存失败' : 'Failed to save file';
  String get errorShare => isZh ? '分享失败' : 'Failed to share file';
  String get errorNoAudio => isZh ? '请先生成音频' : 'Generate audio first';
  String get errorWebUnsupported => isZh
      ? '当前平台不支持保存文件, 请使用桌面或移动端'
      : 'Saving is unsupported on this platform';
  String get errorAudioPlatform => isZh
      ? '当前平台缺少音频播放组件, 请检查应用安装是否完整'
      : 'Audio playback component is unavailable on this platform';
  String get retry => isZh ? '重试' : 'Retry';

  String get donateTip => isZh
      ? '如果这个功能对你有帮助，能请我喝杯咖啡吗？'
      : 'If this feature helps you, could you buy me a coffee?';
  String get donateContinue => isZh ? '继续使用' : 'Continue';
  String get donateClose => isZh ? '关闭' : 'Close';
  String get donateAlt => isZh ? '微信收款码' : 'WeChat Pay QR code';

  String get saved => isZh ? '已保存' : 'Saved';
  String get shared => isZh ? '已分享' : 'Shared';
  String get successGenerated => isZh ? '已生成, 正在试听' : 'Generated, now playing';
  String get voicesFallback => isZh
      ? '语音列表刷新失败, 已使用内置列表'
      : 'Voice refresh failed; using bundled list';
  String get voicesLoaded => isZh ? '语音列表已更新' : 'Voice list updated';
}
