import 'dart:io';

import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class AudioPlatformUnavailable implements Exception {
  const AudioPlatformUnavailable();

  @override
  String toString() => 'Audio platform implementation unavailable';
}

/// 封装 just_audio, 负责临时音频文件与播放/暂停/停止控制。
class AudioController {
  final AudioPlayer _player = AudioPlayer();

  Stream<PlayerState> get stateStream => _player.playerStateStream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Duration? get duration => _player.duration;
  Duration get position => _player.position;
  bool get isPlaying => _player.playing;

  Future<void> playBytes(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}${Platform.pathSeparator}edge-tts-'
      '${DateTime.now().microsecondsSinceEpoch}.mp3',
    );
    await file.writeAsBytes(bytes, flush: true);
    try {
      await _player.setFilePath(file.path);
      await _player.play();
    } on MissingPluginException {
      throw const AudioPlatformUnavailable();
    }
  }

  Future<void> play() => _guard(_player.play);

  /// 从头播放: just_audio 在 completed 状态直接 play() 不可靠。
  Future<void> playFromStart() => _guard(() async {
        await _player.seek(Duration.zero);
        await _player.play();
      });

  Future<void> pause() => _guard(_player.pause);

  Future<void> stop() => _guard(() async {
        await _player.stop();
        if (_player.duration != null) {
          await _player.seek(Duration.zero);
        }
      });

  Future<void> seek(Duration position) => _guard(() => _player.seek(position));

  Future<void> dispose() => _guard(_player.dispose);

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on MissingPluginException {
      // 不支持的平台上静默跳过非关键播放控制, 避免 dispose/stop 抛出未捕获异常。
    }
  }
}
