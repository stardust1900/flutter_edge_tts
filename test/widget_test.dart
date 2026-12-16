import 'package:flutter/material.dart';
import 'package:flutter_edge_tts/controllers/home_controller.dart';
import 'package:flutter_edge_tts/screens/home_screen.dart';
import 'package:flutter_edge_tts/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Desktop home screen renders and updates text counter',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await PreferencesService.create();
    final controller = HomeController(
      preferences: preferences,
      repository: FakeEdgeTtsRepository(sampleVoices()),
      audioController: FakeAudioController(),
    );
    await controller.initialize();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          preferences: preferences,
          controller: controller,
          forceAndroidLayout: false,
        ),
      ),
    );

    expect(find.text('Edge TTS 在线配音'), findsOneWidget);
    expect(find.text('生成并试听'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).first, '你好世界');
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.textContaining('4 / 5000'), findsOneWidget);
  });
}
