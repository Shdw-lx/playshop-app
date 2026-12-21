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
import 'package:playshop_app/shared/widgets/ps_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

const _glass = PsColors.surfaceGlass; // rgba(26,26,34,.55)
const _line = PsColors.white10; // blanc .10
const _muted = PsColors.textSecondary;

/// Panneau « Partager » (maquette H2) : lien, message, garder, autres.
Future<void> showShareSheet(
  BuildContext context, {
  required String path,
  required FavoriteRef item,
}) {
  return showPsSheet<void>(
    context,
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
    final link = shareLink(path);

    Future<void> copy() async {
      Navigator.of(context).pop();
      await Clipboard.setData(ClipboardData(text: link));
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.shareTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: PsColors.textPrimary,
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
                saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                l10n.immersiveSave,
                keep,
                active: saved,
              ),
              _Action(Icons.more_vert_rounded, l10n.shareOthers, soon),
            ],
          ),
          const SizedBox(height: 22),
          _LinkField(link: link, onTap: copy),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap, {this.active = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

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
          width: 78,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _glass,
                  border: Border.all(color: _line),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: active ? PsBrand.link : PsColors.textPrimary,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: PsColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Champ qui affiche le vrai lien ; un appui le copie.
class _LinkField extends StatelessWidget {
  const _LinkField({required this.link, required this.onTap});

  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shown = link.replaceFirst(RegExp(r'^https?://'), '');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Material(
        color: _glass,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: _line),
        ),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _muted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
