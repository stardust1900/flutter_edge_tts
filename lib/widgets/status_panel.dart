import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../l10n/app_strings.dart';
import '../models/synth_status.dart';

class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.controller,
    required this.strings,
  });

  final HomeController controller;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final busy = state.isBusy;
    final error = state.hasError;

    final color = switch (state.phase) {
      SynthPhase.error => const Color(0xFFEF4444),
      SynthPhase.playing => const Color(0xFF22C55E),
      SynthPhase.synthesizing || SynthPhase.preparing => const Color(0xFF22D3EE),
      _ => const Color(0xFF94A3B8),
    };
    final icon = switch (state.phase) {
      SynthPhase.error => Icons.error_outline,
      SynthPhase.playing => Icons.play_circle_fill,
      SynthPhase.paused => Icons.pause_circle_outline,
      SynthPhase.stopped => Icons.stop_circle_outlined,
      SynthPhase.synthesizing || SynthPhase.preparing => Icons.graphic_eq,
      SynthPhase.loadingVoices => Icons.cloud_download_outlined,
      _ => Icons.check_circle_outline,
    };
    final message = state.error ?? state.message ?? strings.statusIdle;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_outlined, color: Color(0xFF6C5CE7)),
                const SizedBox(width: 10),
                Text(strings.statusSection,
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
                if (error)
                  TextButton(
                    onPressed: controller.generate,
                    child: Text(strings.retry),
                  ),
              ],
            ),
            if (busy) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: state.progress > 0 ? state.progress : null,
                  minHeight: 6,
                  backgroundColor: const Color(0x22344755),
                  color: const Color(0xFF22D3EE),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(state.progress * 100).round()}%',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                textAlign: TextAlign.right,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
