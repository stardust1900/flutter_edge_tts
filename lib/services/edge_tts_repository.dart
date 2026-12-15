import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dart_edge_tts/dart_edge_tts.dart';
import 'package:flutter/services.dart';

import '../core/constants.dart';
import '../models/tts_request.dart';
import '../models/voice_option.dart';
import 'preferences_service.dart';

class SynthesisCanceledException implements Exception {
  const SynthesisCanceledException();

  @override
  String toString() => 'Synthesis canceled';
}

class SynthesisTimeoutException implements Exception {
  const SynthesisTimeoutException();

  @override
  String toString() => 'Synthesis timed out';
}

/// 封装 dart_edge_tts: 语音列表缓存与流式合成、取消、进度回调。
class EdgeTtsRepository {
  EdgeTtsRepository([this._preferences]);

  final PreferencesService? _preferences;
  List<VoiceOption>? _voices;

  /// 立即返回内置语音列表, 保证首屏可用。
  Future<List<VoiceOption>> loadVoices() async {
    if (_voices != null) return _voices!;
    final jsonString = await rootBundle.loadString(AppConstants.voicesAsset);
    final decoded = json.decode(jsonString) as Map<String, dynamic>;
    final list = (decoded['voices'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(VoiceOption.fromJson)
        .toList();
    if (list.isEmpty) {
      throw StateError('Bundled voice list is empty');
    }
    _voices = list;
    return list;
  }

  /// 异步刷新网络语音列表; 失败时保留内置列表并抛出异常给上层提示。
  Future<List<VoiceOption>> refreshVoices({bool force = false}) async {
    final updated = _preferences?.voicesUpdatedAt;
    final fresh = updated != null &&
        DateTime.now().difference(updated) < AppConstants.voiceListCacheTtl;
    if (!force && fresh && _voices != null) return _voices!;

    final fetched = await listVoices();
    if (fetched == null || fetched.isEmpty) {
      throw StateError('Remote voice list is empty');
    }
    final voices = fetched.map(VoiceOption.fromLibraryVoice).toList();
    _voices = voices;
    await _preferences?.setInt(
      AppConstants.prefVoicesUpdatedAt,
      DateTime.now().millisecondsSinceEpoch,
    );
    return voices;
  }

  /// 流式合成音频; shouldCancel 返回 true 或看门狗超时时中止。
  Future<Uint8List> synthesize(
    TtsRequest request, {
    required void Function(double progress) onProgress,
    bool Function()? shouldCancel,
  }) async {
    final communicate = Communicate(
      text: request.text,
      voice: request.voice,
      rate: request.formattedRate,
      volume: request.formattedVolume,
      pitch: request.formattedPitch,
    );

    final builder = BytesBuilder(copy: false);
    StreamSubscription<TTSChunk>? subscription;
    Timer? watchdog;
    Object? streamError;
    var canceled = false;
    var timedOut = false;

    void abort({bool timeout = false}) {
      if (canceled || timedOut) return;
      canceled = !timeout;
      timedOut = timeout;
      subscription?.cancel();
    }

    void resetWatchdog() {
      watchdog?.cancel();
      watchdog = Timer(AppConstants.noDataWatchdog, () => abort(timeout: true));
    }

    final maxTimer = Timer(AppConstants.maxSynthesisDuration, () {
      abort(timeout: true);
    });

    onProgress(0.02);
    resetWatchdog();

    try {
      subscription = communicate.stream().listen(
        (TTSChunk chunk) {
          if (shouldCancel?.call() ?? false) {
            abort();
            return;
          }
          resetWatchdog();
          if (chunk.type == TTSChunkType.audio) {
            final data = chunk.data;
            if (data != null && data.isNotEmpty) {
              builder.add(data);
              final estimate = builder.length /
                  (request.text.length * 32 + 1).toDouble();
              onProgress(estimate > 0.95 ? 0.95 : estimate);
            }
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          streamError = error;
          abort(timeout: true);
        },
      );
      await subscription.asFuture<void>();

      if (streamError != null) throw streamError!;
      if (canceled) throw const SynthesisCanceledException();
      if (timedOut) throw const SynthesisTimeoutException();
      if (shouldCancel?.call() ?? false) {
        throw const SynthesisCanceledException();
      }

      final audio = builder.takeBytes();
      if (audio.isEmpty) {
        throw StateError('Empty synthesis result');
      }
      onProgress(1);
      return audio;
    } on Object catch (error) {
      if (error is SynthesisCanceledException ||
          error is SynthesisTimeoutException) {
        rethrow;
      }
      if (canceled) throw const SynthesisCanceledException();
      if (timedOut) throw const SynthesisTimeoutException();
      rethrow;
    } finally {
      watchdog?.cancel();
      maxTimer.cancel();
    }
  }
}
