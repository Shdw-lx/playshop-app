import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_actions.dart';
import 'package:playshop_app/shared/utils/share_link.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Panneau « Partager » (maquette 31) : lien, message, garder, autres.
Future<void> showShareSheet(
  BuildContext context, {
  required String path,
  required FavoriteRef item,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ShareSheet(outer: context, path: path, item: item),
  );
}

class _ShareSheet extends ConsumerWidget {
  const _ShareSheet({
    required this.outer,
    required this.path,
    required this.item,
  });

  /// Contexte de la page : il reste valide après la fermeture du panneau.
  final BuildContext outer;
  final String path;
  final FavoriteRef item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(isFavoriteProvider(item.key));

    Future<void> copy() async {
      Navigator.of(context).pop();
      await Clipboard.setData(ClipboardData(text: shareLink(path)));
      if (outer.mounted) PsToast.success(outer, l10n.shareLinkCopied);
    }

    void soon() {
      Navigator.of(context).pop();
      if (outer.mounted) showComingSoon(outer);
    }

    void keep() {
      Navigator.of(context).pop();
      if (outer.mounted) toggleFavorite(outer, ref, item);
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.shareTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Action(Icons.ios_share_rounded, l10n.shareLink, copy),
                _Action(
                  Icons.chat_bubble_outline_rounded,
                  l10n.shareMessage,
                  soon,
                ),
                _Action(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  l10n.immersiveSave,
                  keep,
                ),
                _Action(Icons.more_horiz_rounded, l10n.shareOthers, soon),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: SizedBox(
          width: 72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .08),
                  border: Border.all(color: PsBrand.fieldBorder),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
