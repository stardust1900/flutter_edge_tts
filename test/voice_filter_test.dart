import 'package:flutter_edge_tts/controllers/home_controller.dart';
import 'package:flutter_edge_tts/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('voice language and gender filters are cascading', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'language': 'zh',
      'voice': 'zh-CN-XiaoxiaoNeural',
    });
    final preferences = await PreferencesService.create();
    final controller = HomeController(
      preferences: preferences,
      repository: FakeEdgeTtsRepository(sampleVoices()),
      audioController: FakeAudioController(),
    );
    addTearDown(controller.dispose);

    await controller.initialize();

    expect(controller.languages, <String>['zh', 'en']);
    expect(
      controller.filteredVoices.map((voice) => voice.shortName).toList(),
      <String>['zh-CN-XiaoxiaoNeural', 'zh-CN-YunxiNeural'],
    );

    controller.setGender('Male');

    expect(controller.filteredVoices, hasLength(1));
    expect(controller.selectedVoice, 'zh-CN-YunxiNeural');
  });
}
