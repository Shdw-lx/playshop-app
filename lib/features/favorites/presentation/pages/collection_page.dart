import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/favorites/data/collections_controller.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/collection_dialogs.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_grid.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Une collection de favoris. [collectionId] == 'all' : tous les favoris.
class CollectionPage extends ConsumerWidget {
  const CollectionPage({super.key, required this.collectionId});

  final String collectionId;

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.favorites);

  Future<void> _delete(BuildContext context, WidgetRef ref, String name) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15123A),
        title: Text(
          l10n.collectionsDelete,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(name, style: const TextStyle(color: PsBrand.bodyText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.collectionsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.collectionsDelete,
              style: const TextStyle(color: PsBrand.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final deleted = await ref
        .read(collectionsProvider.notifier)
        .delete(collectionId);
    if (!context.mounted) return;
    if (deleted) {
      _close(context);
    } else {
      PsToast.error(context, l10n.errorNetwork);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favorites = ref.watch(favoritesProvider);
    final isAll = collectionId == 'all';
    final collection = ref
        .watch(collectionsProvider)
        .where((c) => c.id == collectionId)
        .firstOrNull;

    final keys = isAll
        ? favorites.toList().reversed.toList()
        : [
            for (final k in (collection?.keys ?? const <String>[]).reversed)
              if (favorites.contains(k)) k,
          ];
    final title = isAll ? l10n.favoritesAllTitle : (collection?.name ?? '');

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Row(
                      spacing: 8,
                      children: [
                        PsBackButton(
                          label: l10n.actionGoBack,
                          circled: true,
                          onPressed: () => _close(context),
                        ),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        if (!isAll && collection != null)
                          IconButton(
                            tooltip: l10n.collectionsDelete,
                            onPressed: () =>
                                _delete(context, ref, collection.name),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (keys.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                      child: Text(
                        l10n.collectionsHint,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: PsBrand.bodyText,
                        ),
                      ),
                    ),
                  Expanded(
                    child: FavoriteGrid(
                      keys: keys,
                      emptyText: isAll
                          ? l10n.favoritesEmpty
                          : l10n.collectionsEmpty,
                      onLongPress: (k) => showCollectionPicker(context, k),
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
