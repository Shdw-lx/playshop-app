import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_in_gate.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Ouvre la conversation avec une boutique ou une personne (compte requis).
Future<void> openConversation(
  BuildContext context,
  WidgetRef ref, {
  required PeerKind kind,
  required String id,
  String? offerId,
}) async {
  if (!await requireSignedIn(context, ref)) return;
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  try {
    final c = await ref
        .read(messagingRepositoryProvider)
        .open(kind: kind, id: id, offerId: offerId);
    if (context.mounted) context.push(AppRoutes.conversationPath(c.id));
  } on MessagingUnavailable {
    if (context.mounted) showComingSoon(context);
  } catch (_) {
    if (context.mounted) PsToast.error(context, l10n.chatOpenError);
  }
}
