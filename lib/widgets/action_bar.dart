import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../controllers/home_controller.dart';
import '../l10n/app_strings.dart';
import 'donation_dialog.dart';

const DonationPrompt _donationPrompt = DonationPrompt();
final Random _donationRandom = Random();

class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    required this.controller,
    required this.strings,
    this.shouldShowDonation,
  });

  final HomeController controller;
  final AppStrings strings;
  final bool Function()? shouldShowDonation;

  Future<void> _handleGenerate(BuildContext context) async {
    final generation = controller.generate();
    final shouldShow =
        shouldShowDonation?.call() ?? _donationPrompt.shouldShow(_donationRandom);
    if (shouldShow && context.mounted) {
      unawaited(showDonationDialog(context, strings));
    }
    await generation;
  }

  @override
  Widget build(BuildContext context) {
    final busy = controller.state.isBusy;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _PrimaryButton(
              label: busy ? strings.generating : strings.generate,
              icon: busy ? null : Icons.auto_awesome,
              enabled: controller.canGenerate,
              busy: busy,
              onTap: () => _handleGenerate(context),
            ),
            OutlinedButton.icon(
              onPressed: controller.hasAudio ? controller.saveAudio : null,
              icon: const Icon(Icons.download_rounded),
              label: Text(strings.download),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
            ),
            OutlinedButton.icon(
              onPressed: controller.hasAudio ? controller.shareAudio : null,
              icon: const Icon(Icons.ios_share),
              label: Text(strings.share),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool enabled;
  final bool busy;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: enabled ? 1 : 0.55,
      duration: const Duration(milliseconds: 180),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C5CE7), Color(0xFF4F8DF7), Color(0xFF22D3EE)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: const Color(0x556C5CE7),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? () => onTap() : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, color: Colors.white),
                  if (icon != null || busy) const SizedBox(width: 10),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
