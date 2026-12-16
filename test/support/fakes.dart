import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_edge_tts/models/tts_request.dart';
import 'package:flutter_edge_tts/models/voice_option.dart';
import 'package:flutter_edge_tts/services/audio_controller.dart';
import 'package:flutter_edge_tts/services/edge_tts_repository.dart';
import 'package:just_audio/just_audio.dart';

class FakeEdgeTtsRepository extends EdgeTtsRepository {
  FakeEdgeTtsRepository(this.voices);

  final List<VoiceOption> voices;

  @override
  Future<List<VoiceOption>> loadVoices() async => voices;

  @override
  Future<List<VoiceOption>> refreshVoices({bool force = false}) async => voices;

  @override
  Future<Uint8List> synthesize(
    TtsRequest request, {
    required void Function(double progress) onProgress,
    bool Function()? shouldCancel,
  }) async {
    onProgress(1);
    return Uint8List.fromList(const <int>[0xFF, 0xFB, 0x90, 0x64]);
  }
}

class FakeAudioController extends AudioController {
  final StreamController<PlayerState> _stateController =
      StreamController<PlayerState>.broadcast();

  int playFromStartCalls = 0;
  int playCalls = 0;
  int seekCalls = 0;

  @override
  Stream<PlayerState> get stateStream => _stateController.stream;

  @override
  Stream<Duration> get positionStream => const Stream<Duration>.empty();

  @override
  Stream<Duration?> get durationStream => const Stream<Duration?>.empty();

  void emitCompleted() {
    _stateController.add(
      PlayerState(false, ProcessingState.completed),
    );
  }

  @override
  Future<void> playBytes(Uint8List bytes) async {}

  @override
  Future<void> play() async {
    playCalls++;
  }

  @override
  Future<void> playFromStart() async {
    playFromStartCalls++;
  }

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> seek(Duration position) async {
    seekCalls++;
  }

  @override
  Future<void> dispose() async {
    await _stateController.close();
  }
}

List<VoiceOption> sampleVoices() => const [
      VoiceOption(
        shortName: 'zh-CN-XiaoxiaoNeural',
        friendlyName: 'Xiaoxiao',
        gender: 'Female',
        locale: 'zh-CN',
        language: 'zh',
      ),
      VoiceOption(
        shortName: 'zh-CN-YunxiNeural',
        friendlyName: 'Yunxi',
        gender: 'Male',
        locale: 'zh-CN',
        language: 'zh',
      ),
      VoiceOption(
        shortName: 'en-US-JennyNeural',
        friendlyName: 'Jenny',
        gender: 'Female',
        locale: 'en-US',
        language: 'en',
      ),
    ];
