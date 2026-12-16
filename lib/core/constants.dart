/// 全局常量: 文本限制、默认参数、缓存键与常用语言顺序。
class AppConstants {
  static const int maxTextLength = 5000;
  static const int longTextHintLength = 1000;
  static const int detectSampleLength = 400;

  static const int rateMin = -100;
  static const int rateMax = 100;
  static const int volumeMin = -100;
  static const int volumeMax = 100;
  static const int pitchMin = -50;
  static const int pitchMax = 50;
  static const int sliderStep = 5;

  static const int defaultRate = 0;
  static const int defaultVolume = 0;
  static const int defaultPitch = 0;
  static const String defaultGender = 'All';

  static const List<String> languagePriority = [
    'zh',
    'en',
    'ja',
    'ko',
    'fr',
    'es',
    'de',
  ];

  static const String defaultUiLanguage = 'zh';
  static const String voicesAsset = 'assets/voices.json';

  static const String prefUiLanguage = 'ui_language';
  static const String prefRate = 'rate';
  static const String prefVolume = 'volume';
  static const String prefPitch = 'pitch';
  static const String prefLanguage = 'language';
  static const String prefGender = 'gender';
  static const String prefVoice = 'voice';
  static const String prefVoicesUpdatedAt = 'voices_updated_at';

  static const Duration voiceListCacheTtl = Duration(days: 7);
  static const Duration noDataWatchdog = Duration(seconds: 25);
  static const Duration maxSynthesisDuration = Duration(seconds: 120);
}
