import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../l10n/app_strings.dart';
import 'parameter_card.dart';
import 'voice_selector_card.dart';

/// Android 端抽屉: 收纳语音选择与参数配置。
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.controller,
    required this.strings,
  });

  final HomeController controller;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF111A35), Color(0xFF1B2446)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                margin: EdgeInsets.zero,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6C5CE7), Color(0xFF22D3EE)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.graphic_eq, color: Colors.white, size: 34),
                    const Spacer(),
                    Text(
                      strings.appTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${strings.voiceSection} · ${strings.parameterSection}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xE6FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'zh', label: Text('中文')),
                    ButtonSegment(value: 'en', label: Text('EN')),
                  ],
                  selected: <String>{controller.uiLanguage},
                  onSelectionChanged: (selection) =>
                      controller.setUiLanguage(selection.first),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VoiceSelectorCard(
                        controller: controller,
                        strings: strings,
                      ),
                      const SizedBox(height: 16),
                      ParameterCard(
                        controller: controller,
                        strings: strings,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
