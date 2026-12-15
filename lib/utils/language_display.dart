import '../models/voice_option.dart';

/// 语言下拉展示: 国旗国家码 + 中/英语言名。
/// 国旗映射与 edge-tts 网站 LANG_FLAG_PREF 保持一致。
class LanguageDisplay {
  static const Map<String, String> flagOverrides = {
    'en': 'us',
    'es': 'es',
    'fr': 'fr',
    'de': 'de',
    'pt': 'br',
    'ar': 'sa',
    'it': 'it',
    'nl': 'nl',
    'ru': 'ru',
    'zh': 'cn',
    'ja': 'jp',
    'ko': 'kr',
    'ms': 'my',
    'ta': 'in',
    'ur': 'pk',
    'bn': 'bd',
    'sw': 'ke',
    'fil': 'ph',
    'ca': 'es',
    'eu': 'es',
    'gl': 'es',
    'yue': 'cn',
    'zh-tw': 'cn',
    'zh-cn': 'cn',
  };

  static const Map<String, String> _zhNames = {
    'af': '南非荷兰语', 'am': '阿姆哈拉语', 'ar': '阿拉伯语', 'az': '阿塞拜疆语',
    'bg': '保加利亚语', 'bn': '孟加拉语', 'bs': '波斯尼亚语', 'ca': '加泰罗尼亚语',
    'cs': '捷克语', 'cy': '威尔士语', 'da': '丹麦语', 'de': '德语',
    'el': '希腊语', 'en': '英语', 'es': '西班牙语', 'et': '爱沙尼亚语',
    'fa': '波斯语', 'fi': '芬兰语', 'fil': '菲律宾语', 'fr': '法语',
    'ga': '爱尔兰语', 'gl': '加利西亚语', 'gu': '古吉拉特语', 'he': '希伯来语',
    'hi': '印地语', 'hr': '克罗地亚语', 'hu': '匈牙利语', 'id': '印尼语',
    'is': '冰岛语', 'it': '意大利语', 'iu': '因纽特语', 'ja': '日语',
    'jv': '爪哇语', 'ka': '格鲁吉亚语', 'kk': '哈萨克语', 'km': '高棉语',
    'kn': '卡纳达语', 'ko': '韩语', 'lo': '老挝语', 'lt': '立陶宛语',
    'lv': '拉脱维亚语', 'mk': '马其顿语', 'ml': '马拉雅拉姆语', 'mn': '蒙古语',
    'mr': '马拉地语', 'ms': '马来语', 'mt': '马耳他语', 'my': '缅甸语',
    'nb': '挪威语', 'ne': '尼泊尔语', 'nl': '荷兰语', 'pl': '波兰语',
    'ps': '普什图语', 'pt': '葡萄牙语', 'ro': '罗马尼亚语', 'ru': '俄语',
    'si': '僧伽罗语', 'sk': '斯洛伐克语', 'sl': '斯洛文尼亚语', 'so': '索马里语',
    'sq': '阿尔巴尼亚语', 'sr': '塞尔维亚语', 'su': '巽他语', 'sv': '瑞典语',
    'sw': '斯瓦希里语', 'ta': '泰米尔语', 'te': '泰卢固语', 'th': '泰语',
    'tr': '土耳其语', 'uk': '乌克兰语', 'ur': '乌尔都语', 'uz': '乌兹别克语',
    'vi': '越南语', 'zh': '中文', 'zu': '祖鲁语',
  };

  static const Map<String, String> _enNames = {
    'af': 'Afrikaans', 'am': 'Amharic', 'ar': 'Arabic', 'az': 'Azerbaijani',
    'bg': 'Bulgarian', 'bn': 'Bengali', 'bs': 'Bosnian', 'ca': 'Catalan',
    'cs': 'Czech', 'cy': 'Welsh', 'da': 'Danish', 'de': 'German',
    'el': 'Greek', 'en': 'English', 'es': 'Spanish', 'et': 'Estonian',
    'fa': 'Persian', 'fi': 'Finnish', 'fil': 'Filipino', 'fr': 'French',
    'ga': 'Irish', 'gl': 'Galician', 'gu': 'Gujarati', 'he': 'Hebrew',
    'hi': 'Hindi', 'hr': 'Croatian', 'hu': 'Hungarian', 'id': 'Indonesian',
    'is': 'Icelandic', 'it': 'Italian', 'iu': 'Inuktitut', 'ja': 'Japanese',
    'jv': 'Javanese', 'ka': 'Georgian', 'kk': 'Kazakh', 'km': 'Khmer',
    'kn': 'Kannada', 'ko': 'Korean', 'lo': 'Lao', 'lt': 'Lithuanian',
    'lv': 'Latvian', 'mk': 'Macedonian', 'ml': 'Malayalam', 'mn': 'Mongolian',
    'mr': 'Marathi', 'ms': 'Malay', 'mt': 'Maltese', 'my': 'Burmese',
    'nb': 'Norwegian Bokmål', 'ne': 'Nepali', 'nl': 'Dutch', 'pl': 'Polish',
    'ps': 'Pashto', 'pt': 'Portuguese', 'ro': 'Romanian', 'ru': 'Russian',
    'si': 'Sinhala', 'sk': 'Slovak', 'sl': 'Slovenian', 'so': 'Somali',
    'sq': 'Albanian', 'sr': 'Serbian', 'su': 'Sundanese', 'sv': 'Swedish',
    'sw': 'Swahili', 'ta': 'Tamil', 'te': 'Telugu', 'th': 'Thai',
    'tr': 'Turkish', 'uk': 'Ukrainian', 'ur': 'Urdu', 'uz': 'Uzbek',
    'vi': 'Vietnamese', 'zh': 'Chinese (Mandarin)', 'zu': 'Zulu',
  };

  /// 优先使用网站偏好映射; 否则从同语言发音人的 Locale 末段派生。
  static String countryCodeForLanguage(String language, List<VoiceOption> voices) {
    final key = language.toLowerCase();
    final override = flagOverrides[key];
    if (override != null) return override;

    for (final voice in voices) {
      if (voice.language.toLowerCase() != key) continue;
      final parts = voice.locale.replaceAll('_', '-').split('-');
      final candidate = parts.isEmpty ? '' : parts.last.toLowerCase();
      if (_isCountryCode(candidate)) return candidate;
    }
    return _isCountryCode(key) ? key : '';
  }

  static String languageName(String code, {required bool isZh}) {
    final key = code.toLowerCase();
    if (isZh) return _zhNames[key] ?? _enNames[key] ?? code;
    return _enNames[key] ?? code;
  }

  static String flagAssetForCountry(String countryCode) =>
      'assets/flags/${countryCode.toLowerCase()}.png';

  static bool _isCountryCode(String value) =>
      value.length == 2 && RegExp(r'^[a-z]{2}$').hasMatch(value);
}
