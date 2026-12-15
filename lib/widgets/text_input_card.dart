import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../core/constants.dart';
import '../l10n/app_strings.dart';
import '../utils/text_formatter.dart';

class TextInputCard extends StatelessWidget {
  const TextInputCard({
    super.key,
    required this.controller,
    required this.strings,
  });

  final HomeController controller;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final text = controller.textController.text;
    final count = TextFormatter.charCount(text);
    final showLongHint = TextFormatter.needsLongHint(text);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.article_outlined, color: Color(0xFF22D3EE)),
                const SizedBox(width: 10),
                Text(strings.inputLabel, style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                IconButton(
                  tooltip: strings.clear,
                  onPressed: controller.clearText,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.textController,
              onChanged: controller.onTextChanged,
              maxLines: 8,
              maxLength: AppConstants.maxTextLength,
              decoration: InputDecoration(
                hintText: strings.inputHint,
                alignLabelWithHint: true,
                counterText: '$count / ${AppConstants.maxTextLength} ${strings.characters}',
              ),
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
            if (showLongHint)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        size: 16, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        strings.longTextHint,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
