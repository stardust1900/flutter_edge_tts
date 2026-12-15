import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../l10n/app_strings.dart';
import '../models/synth_status.dart';
import '../utils/text_formatter.dart';

class AudioPlayerCard extends StatelessWidget {
  const AudioPlayerCard({
    super.key,
    required this.controller,
    required this.strings,
  });

  final HomeController controller;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final hasAudio = controller.hasAudio;
    final playing = controller.state.phase == SynthPhase.playing;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.headphones, color: Color(0xFF22D3EE)),
                const SizedBox(width: 10),
                Text(strings.playerSection,
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 12),
            if (!hasAudio)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: const Color(0x0FFFFFFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.audiotrack,
                    size: 42, color: Colors.white.withValues(alpha: 0.16)),
              )
            else
              StreamBuilder<Duration>(
                stream: controller.positionStream,
                initialData: Duration.zero,
                builder: (context, positionSnapshot) {
                  final position = positionSnapshot.data ?? Duration.zero;
                  return StreamBuilder<Duration?>(
                    stream: controller.durationStream,
                    builder: (context, durationSnapshot) {
                      final duration = durationSnapshot.data ?? Duration.zero;
                      final maxMs = duration.inMilliseconds > 0
                          ? duration.inMilliseconds.toDouble()
                          : 1.0;
                      final currentMs = position.inMilliseconds
                          .clamp(0, maxMs.round())
                          .toDouble();
                      return Column(
                        children: [
                          Row(
                            children: [
                              IconButton.filled(
                                tooltip: playing ? strings.pause : strings.play,
                                onPressed: controller.togglePlayback,
                                icon: Icon(
                                  playing ? Icons.pause : Icons.play_arrow,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(TextFormatter.durationText(position)),
                              Expanded(
                                child: Slider(
                                  value: currentMs,
                                  max: maxMs,
                                  onChanged: (value) =>
                                      controller.seek(Duration(milliseconds: value.round())),
                                ),
                              ),
                              Text(TextFormatter.durationText(duration)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: controller.togglePlayback,
                                icon: const Icon(Icons.replay),
                                label: Text(
                                  playing ? strings.pause : strings.replay,
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: controller.stop,
                                icon: const Icon(Icons.stop_circle_outlined),
                                label: Text(strings.stop),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
