import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Menu d'une conversation (appui long) : lue / non lue.
Future<void> showConversationActions(
  BuildContext context,
  WidgetRef ref,
  Conversation conversation,
) async {
  final l10n = AppLocalizations.of(context);
  final markRead = conversation.unreadCount > 0;

  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: PsBrand.welcomeBackgroundMid,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListTile(
        leading: Icon(
          markRead
              ? Icons.mark_email_read_outlined
              : Icons.mark_email_unread_outlined,
          color: Colors.white,
        ),
        title: Text(
          markRead ? l10n.messagesMarkRead : l10n.messagesMarkUnread,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        onTap: () => Navigator.of(ctx).pop(true),
      ),
    ),
  );
  if (confirmed != true) return;

  final ok = await ref
      .read(conversationsProvider.notifier)
      .setRead(conversation.id, read: markRead);
  if (!ok && context.mounted) PsToast.error(context, l10n.messagesActionError);
}
