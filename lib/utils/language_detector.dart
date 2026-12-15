import '../core/constants.dart';

/// 本地脚本启发式语言检测: 不依赖云函数, 覆盖中文/日文/韩文/拉丁文本。
class LanguageDetector {
  static String? detect(String input) {
    final text = input.trim();
    if (text.isEmpty) return null;
    final sample = text.length > AppConstants.detectSampleLength
        ? text.substring(0, AppConstants.detectSampleLength)
        : text;

    var han = 0;
    var kana = 0;
    var hangul = 0;
    var latin = 0;

    for (final rune in sample.runes) {
      if ((rune >= 0x3040 && rune <= 0x30FF) ||
          (rune >= 0x31F0 && rune <= 0x31FF)) {
        kana++;
      } else if (rune >= 0xAC00 && rune <= 0xD7AF) {
        hangul++;
      } else if ((rune >= 0x3400 && rune <= 0x4DBF) ||
          (rune >= 0x4E00 && rune <= 0x9FFF) ||
          (rune >= 0xF900 && rune <= 0xFAFF)) {
        han++;
      } else if ((rune >= 0x41 && rune <= 0x5A) ||
          (rune >= 0x61 && rune <= 0x7A)) {
        latin++;
      }
    }

    if (kana > 0) return 'ja';
    if (hangul > 0) return 'ko';
    if (han > 0 && han >= latin) return 'zh';
    if (latin > 0) return 'en';
    return null;
  }
}
