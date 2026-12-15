import 'package:flutter_edge_tts/core/constants.dart';
import 'package:flutter_edge_tts/utils/text_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextFormatter', () {
    test('formats signed parameters', () {
      expect(TextFormatter.signedPercent(0), '+0%');
      expect(TextFormatter.signedPercent(-25), '-25%');
      expect(TextFormatter.signedHertz(10), '+10Hz');
      expect(TextFormatter.signedHertz(-50), '-50Hz');
    });

    test('counts characters and detects long text hint', () {
      expect(TextFormatter.charCount('  hello  '), 5);
      expect(
        TextFormatter.needsLongHint('a' * AppConstants.longTextHintLength),
        isFalse,
      );
      expect(
        TextFormatter.needsLongHint('a' * (AppConstants.longTextHintLength + 1)),
        isTrue,
      );
    });

    test('formats duration', () {
      expect(TextFormatter.durationText(const Duration(seconds: 65)), '01:05');
    });
  });
}
