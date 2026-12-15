import '../core/constants.dart';

class TextFormatter {
  static String signedPercent(int value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix$value%';
  }

  static String signedHertz(int value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value}Hz';
  }

  static int charCount(String text) => text.trim().length;

  static bool needsLongHint(String text) =>
      charCount(text) > AppConstants.longTextHintLength;

  static String durationText(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
