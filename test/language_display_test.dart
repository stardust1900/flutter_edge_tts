import 'package:flutter_edge_tts/models/voice_option.dart';
import 'package:flutter_edge_tts/utils/language_display.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  group('LanguageDisplay', () {
    test('uses flag overrides for common languages', () {
      expect(LanguageDisplay.countryCodeForLanguage('zh', sampleVoices()), 'cn');
      expect(LanguageDisplay.countryCodeForLanguage('en', sampleVoices()), 'us');
      expect(LanguageDisplay.countryCodeForLanguage('pt', sampleVoices()), 'br');
    });

    test('derives country code from locale when no override exists', () {
      const voices = <VoiceOption>[
        VoiceOption(
          shortName: 'af-ZA-AdriNeural',
          friendlyName: 'Adri',
          gender: 'Male',
          locale: 'af-ZA',
          language: 'af',
        ),
      ];
      expect(LanguageDisplay.countryCodeForLanguage('af', voices), 'za');
    });

    test('returns localized language names', () {
      expect(LanguageDisplay.languageName('zh', isZh: true), '中文');
      expect(LanguageDisplay.languageName('zh', isZh: false), 'Chinese (Mandarin)');
      expect(LanguageDisplay.languageName('ja', isZh: true), '日语');
      expect(LanguageDisplay.languageName('ja', isZh: false), 'Japanese');
    });

    test('builds flag asset path', () {
      expect(LanguageDisplay.flagAssetForCountry('CN'), 'assets/flags/cn.png');
    });
  });
}
