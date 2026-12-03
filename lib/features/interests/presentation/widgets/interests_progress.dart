import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// « Tes préférences » : segments qui se remplissent, et message du minimum.
class InterestsProgress extends StatelessWidget {
  const InterestsProgress({super.key, required this.count, required this.min});

  final int count;
  final int min;

  static const _segments = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reached = count >= min;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 10,
            children: [
              const Icon(Icons.star_border_rounded, color: PsBrand.link),
              Expanded(
                child: Text(
                  l10n.interestsPrefs,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                l10n.interestsSelectedCount(count),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: PsBrand.link,
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              for (var i = 0; i < _segments; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 7,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: i < count ? PsBrand.vivid : null,
                      color: i < count ? null : PsBrand.dotOff,
                    ),
                  ),
                ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(
                reached
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: 20,
                color: reached ? PsBrand.link : PsBrand.fieldHint,
              ),
              Flexible(
                child: Text(
                  reached
                      ? l10n.interestsMinReached
                      : l10n.interestsRemaining(min - count),
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: PsBrand.bodyText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
