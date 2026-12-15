import 'package:flutter_edge_tts/utils/language_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LanguageDetector', () {
    test('detects Chinese, Japanese, Korean and Latin text', () {
      expect(LanguageDetector.detect('你好，这是一段中文测试'), 'zh');
      expect(LanguageDetector.detect('こんにちは世界'), 'ja');
      expect(LanguageDetector.detect('안녕하세요 세계'), 'ko');
      expect(LanguageDetector.detect('Hello world'), 'en');
    });

    test('returns null for empty or symbol-only text', () {
      expect(LanguageDetector.detect('   '), isNull);
      expect(LanguageDetector.detect('！！！'), isNull);
    });
  });
}
