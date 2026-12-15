/// 一次 Edge TTS 合成所需的规范化参数。
class TtsRequest {
  const TtsRequest({
    required this.text,
    required this.voice,
    required this.rate,
    required this.volume,
    required this.pitch,
  });

  final String text;
  final String voice;
  final int rate;
  final int volume;
  final int pitch;

  String get formattedRate => _signed(rate, '%');
  String get formattedVolume => _signed(volume, '%');
  String get formattedPitch => _signed(pitch, 'Hz');

  /// 用于缓存/去重, 文本原样参与, 保证相同输入与参数得到同一 key。
  String get fingerprint => '$voice|$formattedRate|$formattedVolume|$formattedPitch|$text';

  static String _signed(int value, String unit) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix$value$unit';
  }
}
