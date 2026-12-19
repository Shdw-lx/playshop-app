import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_editor_page.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_filters.dart';
import 'package:playshop_app/shared/utils/pick_post_image.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Taille maximale d'une photo acceptée par le serveur.
const maxPostImageBytes = 5 * 1024 * 1024;

/// Choisit une photo et refuse celle que le serveur n'acceptera pas.
/// Renvoie `null` si on annule ou si la photo est refusée (message affiché).
Future<Uint8List?> pickCheckedPhoto(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  try {
    final bytes = await pickPostImage();
    if (bytes == null || !context.mounted) return null;
    if (bytes.lengthInBytes > maxPostImageBytes) {
      PsToast.error(context, l10n.errorImageTooLarge);
      return null;
    }
    return bytes;
  } catch (_) {
    if (context.mounted) PsToast.error(context, l10n.createPostPhotoError);
    return null;
  }
}

/// Ouvre l'éditeur photo (P1). Si on le quitte, on garde la photo d'origine.
Future<Uint8List> retouchPhoto(
  BuildContext context,
  Uint8List bytes, {
  PhotoTool tool = PhotoTool.crop,
}) async {
  final edited = await Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PhotoEditorPage(bytes: bytes, tool: tool),
    ),
  );
  return edited ?? bytes;
}
