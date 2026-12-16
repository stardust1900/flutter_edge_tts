import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../l10n/app_strings.dart';
import '../services/preferences_service.dart';
import '../widgets/action_bar.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_toast.dart';
import '../widgets/audio_player_card.dart';
import '../widgets/parameter_card.dart';
import '../widgets/status_panel.dart';
import '../widgets/text_input_card.dart';
import '../widgets/voice_selector_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.preferences,
    this.controller,
    this.forceAndroidLayout,
    this.shouldShowDonation,
  });

  final PreferencesService preferences;
  final HomeController? controller;
  final bool? forceAndroidLayout;
  final bool Function()? shouldShowDonation;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    controller = widget.controller ??
        HomeController(preferences: widget.preferences);
    controller.onMessage = (message, {bool isError = false}) {
      if (!mounted) return;
      AppToast.show(context, message, isError: isError);
    };
    if (_ownsController) controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) controller.dispose();
    super.dispose();
  }

  static const BoxDecoration _background = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0B1020), Color(0xFF111A35), Color(0xFF1B2446)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final strings = controller.strings;
        final isAndroid = widget.forceAndroidLayout ??
            (defaultTargetPlatform == TargetPlatform.android);
        return Scaffold(
          backgroundColor: Colors.transparent,
          drawer: isAndroid
              ? AppDrawer(controller: controller, strings: strings)
              : null,
          body: DecoratedBox(
            decoration: _background,
            child: SafeArea(
              child: isAndroid
                  ? _buildAndroidBody(strings)
                  : _buildDesktopBody(strings),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAndroidBody(AppStrings strings) {
    return Column(
      children: [
        _Header(controller: controller, showMenu: true, showSubtitle: false),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextInputCard(controller: controller, strings: strings),
                  const SizedBox(height: 18),
                  ActionBar(
                    controller: controller,
                    strings: strings,
                    shouldShowDonation: widget.shouldShowDonation,
                  ),
                  const SizedBox(height: 18),
                  AudioPlayerCard(controller: controller, strings: strings),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopBody(AppStrings strings) {
    return Column(
      children: [
        _Header(controller: controller),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 900;
                    final gap = const SizedBox(height: 18);
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextInputCard(
                                    controller: controller, strings: strings),
                                gap,
                                ActionBar(
                                  controller: controller,
                                  strings: strings,
                                  shouldShowDonation:
                                      widget.shouldShowDonation,
                                ),
                                gap,
                                AudioPlayerCard(
                                    controller: controller, strings: strings),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                VoiceSelectorCard(
                                    controller: controller, strings: strings),
                                gap,
                                ParameterCard(
                                    controller: controller, strings: strings),
                                gap,
                                StatusPanel(
                                    controller: controller, strings: strings),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextInputCard(
                            controller: controller, strings: strings),
                        gap,
                        VoiceSelectorCard(
                            controller: controller, strings: strings),
                        gap,
                        ParameterCard(
                            controller: controller, strings: strings),
                        gap,
                        ActionBar(
                          controller: controller,
                          strings: strings,
                          shouldShowDonation: widget.shouldShowDonation,
                        ),
                        gap,
                        StatusPanel(controller: controller, strings: strings),
                        gap,
                        AudioPlayerCard(
                            controller: controller, strings: strings),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            strings.footer,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    this.showMenu = false,
    this.showSubtitle = true,
  });

  final HomeController controller;
  final bool showMenu;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final strings = controller.strings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showMenu) ...[
            IconButton(
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu),
            ),
            const SizedBox(width: 6),
          ],
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C5CE7), Color(0xFF22D3EE)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.graphic_eq, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.appTitle,
                  style: Theme.of(context).textTheme.headlineLarge,
                  overflow: TextOverflow.ellipsis,
                ),
                if (showSubtitle) ...[
                  const SizedBox(height: 4),
                  Text(
                    strings.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (!showMenu)
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'zh', label: Text('中文')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: <String>{controller.uiLanguage},
              onSelectionChanged: (selection) =>
                  controller.setUiLanguage(selection.first),
            ),
        ],
      ),
    );
  }
}
