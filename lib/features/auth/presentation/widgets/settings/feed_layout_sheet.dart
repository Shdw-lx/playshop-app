import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/feed_layout_provider.dart';

/// Panneau pour choisir l'affichage du fil : liste ou immersif.
Future<void> showFeedLayoutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _LayoutSheet(),
  );
}

class _LayoutSheet extends ConsumerWidget {
  const _LayoutSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final layout = ref.watch(feedLayoutProvider);

    void choose(FeedLayout value) {
      ref.read(feedLayoutProvider.notifier).choose(value);
      Navigator.of(context).pop();
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.settingsFeedLayoutTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.settingsFeedLayoutHelp,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: PsBrand.bodyText,
              ),
            ),
            const SizedBox(height: 16),
            _Option(
              title: l10n.settingsFeedLayoutList,
              body: l10n.settingsFeedLayoutListBody,
              icon: Icons.view_agenda_outlined,
              selected: layout == FeedLayout.list,
              onTap: () => choose(FeedLayout.list),
            ),
            const SizedBox(height: 12),
            _Option(
              title: l10n.settingsFeedLayoutImmersive,
              body: l10n.settingsFeedLayoutImmersiveBody,
              icon: Icons.smartphone_rounded,
              selected: layout == FeedLayout.immersive,
              onTap: () => choose(FeedLayout.immersive),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.body,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String body;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $body',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: PsBrand.cardFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? PsBrand.link : PsBrand.fieldBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            spacing: 14,
            children: [
              Icon(
                icon,
                size: 28,
                color: selected ? PsBrand.link : Colors.white,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: PsBrand.bodyText,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded, color: PsBrand.link),
            ],
          ),
        ),
      ),
    );
  }
}
