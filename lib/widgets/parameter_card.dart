import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../core/constants.dart';
import '../l10n/app_strings.dart';
import '../utils/text_formatter.dart';

class ParameterCard extends StatelessWidget {
  const ParameterCard({
    super.key,
    required this.controller,
    required this.strings,
  });

  final HomeController controller;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.tune, color: Color(0xFF22D3EE)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.parameterSection,
                    style: Theme.of(context).textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: controller.resetParameters,
                  icon: const Icon(Icons.restart_alt, size: 16),
                  label: Text(strings.reset),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ParameterSlider(
              label: strings.rateLabel,
              value: controller.rate,
              min: AppConstants.rateMin,
              max: AppConstants.rateMax,
              display: TextFormatter.signedPercent(controller.rate),
              onChanged: controller.setRate,
            ),
            _ParameterSlider(
              label: strings.volumeLabel,
              value: controller.volume,
              min: AppConstants.volumeMin,
              max: AppConstants.volumeMax,
              display: TextFormatter.signedPercent(controller.volume),
              onChanged: controller.setVolume,
            ),
            _ParameterSlider(
              label: strings.pitchLabel,
              value: controller.pitch,
              min: AppConstants.pitchMin,
              max: AppConstants.pitchMax,
              display: TextFormatter.signedHertz(controller.pitch),
              onChanged: controller.setPitch,
            ),
          ],
        ),
      ),
    );
  }
}

class _ParameterSlider extends StatelessWidget {
  const _ParameterSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String display;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(color: Color(0xFFCBD5E1))),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0x2222D3EE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                display,
                style: const TextStyle(
                  color: Color(0xFF22D3EE),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: ((max - min) ~/ AppConstants.sliderStep),
          label: display,
          onChanged: (next) => onChanged(next.round()),
        ),
      ],
    );
  }
}
