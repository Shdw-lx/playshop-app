import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Garde ou retire un élément, puis le confirme par une petite notification.
/// Si le serveur refuse (hors ligne…), l'état revient comme avant.
Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  FavoriteRef item,
) async {
  final l10n = AppLocalizations.of(context);
  try {
    final added = await ref.read(favoritesProvider.notifier).toggle(item);
    if (!context.mounted) return;
    PsToast.success(context, added ? l10n.favoriteAdded : l10n.favoriteRemoved);
  } catch (_) {
    if (!context.mounted) return;
    PsToast.error(context, l10n.errorNetwork);
  }
}
