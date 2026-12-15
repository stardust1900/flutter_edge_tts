import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../core/constants.dart';
import '../l10n/app_strings.dart';
import '../models/voice_option.dart';
import '../utils/language_display.dart';

class VoiceSelectorCard extends StatefulWidget {
  const VoiceSelectorCard({
    super.key,
    required this.controller,
    required this.strings,
  });

  final HomeController controller;
  final AppStrings strings;

  @override
  State<VoiceSelectorCard> createState() => _VoiceSelectorCardState();
}

class _VoiceSelectorCardState extends State<VoiceSelectorCard> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final controller = widget.controller;
    final languages = controller.languages;
    final languageValue =
        languages.contains(controller.language) ? controller.language : null;

    var voices = controller.filteredVoices;
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      voices = voices
          .where((voice) =>
              voice.shortName.toLowerCase().contains(query) ||
              voice.friendlyName.toLowerCase().contains(query))
          .toList();
    }
    final selected = controller.selectedVoice;
    final voiceOptions = <VoiceOption>[...voices];
    if (selected != null &&
        !voiceOptions.any((voice) => voice.shortName == selected)) {
      final existing = controller.allVoices
          .where((voice) => voice.shortName == selected)
          .toList();
      voiceOptions.addAll(existing);
    }
    final voiceValue = selected != null &&
            voiceOptions.any((voice) => voice.shortName == selected)
        ? selected
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.record_voice_over_outlined,
                    color: Color(0xFF4F8DF7)),
                const SizedBox(width: 10),
                Text(strings.voiceSection,
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              initialValue: languageValue,
              decoration: InputDecoration(labelText: strings.languageLabel),
              isExpanded: true,
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: _LanguageRow(label: strings.genderAll),
                ),
                for (final language in languages)
                  DropdownMenuItem<String?>(
                    value: language,
                    child: _LanguageRow(
                      countryCode: LanguageDisplay.countryCodeForLanguage(
                        language,
                        controller.allVoices,
                      ),
                      label: LanguageDisplay.languageName(
                        language,
                        isZh: strings.isZh,
                      ),
                      code: language,
                    ),
                  ),
              ],
              onChanged: controller.setLanguage,
            ),
            const SizedBox(height: 14),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: AppConstants.defaultGender,
                  label: Text(strings.genderAll),
                ),
                ButtonSegment(
                  value: 'Female',
                  label: Text(strings.genderFemale),
                ),
                ButtonSegment(
                  value: 'Male',
                  label: Text(strings.genderMale),
                ),
              ],
              selected: <String>{controller.gender},
              onSelectionChanged: (selection) {
                controller.setGender(selection.first);
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: strings.searchVoice,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: voiceValue,
              decoration: InputDecoration(labelText: strings.voiceLabel),
              isExpanded: true,
              hint: Text(strings.voiceEmpty),
              items: voiceOptions.isEmpty
                  ? [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(strings.noMatchingVoice),
                      ),
                    ]
                  : [
                      for (final voice in voiceOptions)
                        DropdownMenuItem<String?>(
                          value: voice.shortName,
                          child: Text(
                            voice.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
              onChanged: voiceOptions.isEmpty
                  ? null
                  : (value) {
                      if (value != null) controller.setVoice(value);
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    this.countryCode = '',
    required this.label,
    this.code = '',
  });

  final String countryCode;
  final String label;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (countryCode.isEmpty)
          const Icon(Icons.language, size: 18, color: Color(0xFF94A3B8))
        else
          Image.asset(
            LanguageDisplay.flagAssetForCountry(countryCode),
            width: 22,
            height: 16,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => SizedBox(
              width: 22,
              height: 16,
              child: Center(
                child: Text(
                  countryCode.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (code.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(
            '($code)',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ],
    );
  }
}
