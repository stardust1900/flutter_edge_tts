import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_edge_tts/controllers/home_controller.dart';
import 'package:flutter_edge_tts/l10n/app_strings.dart';
import 'package:flutter_edge_tts/screens/home_screen.dart';
import 'package:flutter_edge_tts/services/preferences_service.dart';
import 'package:flutter_edge_tts/widgets/donation_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

class _FixedRandom implements Random {
  _FixedRandom(this.value);

  final double value;

  @override
  bool nextBool() => value >= 0.5;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('DonationPrompt uses configured probability', () {
    const prompt = DonationPrompt(probability: 0.25);
    expect(prompt.shouldShow(_FixedRandom(0.1)), isTrue);
    expect(prompt.shouldShow(_FixedRandom(0.25)), isFalse);
    expect(prompt.shouldShow(_FixedRandom(0.9)), isFalse);
  });

  testWidgets('donation dialog shows QR image, copy, and closes', (tester) async {
    const strings = AppStrings(true);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showDonationDialog(context, strings),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('如果这个功能对你有帮助，能请我喝杯咖啡吗？'), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect((image.image as AssetImage).assetName, 'assets/wechat-pay.jpg');

    await tester.tap(find.text('继续使用'));
    await tester.pumpAndSettle();
    expect(find.text('如果这个功能对你有帮助，能请我喝杯咖啡吗？'), findsNothing);
  });

  testWidgets('generate click shows dialog when callback returns true',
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
          shouldShowDonation: () => true,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, '你好世界');
    await tester.pump();
    await tester.tap(find.text('生成并试听'));
    await tester.pumpAndSettle();

    expect(find.text('如果这个功能对你有帮助，能请我喝杯咖啡吗？'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(controller.hasAudio, isTrue);

    await tester.tap(find.text('继续使用'));
    await tester.pumpAndSettle();
    expect(find.text('如果这个功能对你有帮助，能请我喝杯咖啡吗？'), findsNothing);
  });

  testWidgets('generate click skips dialog when callback returns false',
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
          shouldShowDonation: () => false,
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, '你好世界');
    await tester.pump();
    await tester.tap(find.text('生成并试听'));
    await tester.pumpAndSettle();

    expect(find.text('如果这个功能对你有帮助，能请我喝杯咖啡吗？'), findsNothing);
    expect(controller.hasAudio, isTrue);
  });
}
