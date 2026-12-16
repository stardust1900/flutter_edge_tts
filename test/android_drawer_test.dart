import 'package:flutter/material.dart';
import 'package:flutter_edge_tts/controllers/home_controller.dart';
import 'package:flutter_edge_tts/screens/home_screen.dart';
import 'package:flutter_edge_tts/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android main screen is minimal and drawer holds settings',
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
          forceAndroidLayout: true,
        ),
      ),
    );

    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.text('生成并试听'), findsOneWidget);
    expect(find.text('下载 MP3'), findsOneWidget);
    expect(find.text('分享'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('语音选择'), findsOneWidget);
    expect(find.text('语音参数'), findsOneWidget);
    expect(find.text('任务状态'), findsNothing);
  });
}
