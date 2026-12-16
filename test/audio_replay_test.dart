import 'package:flutter_edge_tts/controllers/home_controller.dart';
import 'package:flutter_edge_tts/models/synth_status.dart';
import 'package:flutter_edge_tts/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('completed playback resets progress and replays from start', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await PreferencesService.create();
    final audio = FakeAudioController();
    final controller = HomeController(
      preferences: preferences,
      repository: FakeEdgeTtsRepository(sampleVoices()),
      audioController: audio,
    );
    addTearDown(controller.dispose);

    await controller.initialize();
    controller.textController.text = '你好世界';
    await controller.generate();

    expect(controller.state.phase, SynthPhase.playing);

    audio.emitCompleted();
    await Future<void>.delayed(Duration.zero);

    expect(controller.state.phase, SynthPhase.stopped);
    expect(controller.state.progress, 0);
    expect(audio.seekCalls, greaterThanOrEqualTo(1));

    await controller.togglePlayback();

    expect(audio.playFromStartCalls, 1);
    expect(controller.state.phase, SynthPhase.playing);
  });
}
