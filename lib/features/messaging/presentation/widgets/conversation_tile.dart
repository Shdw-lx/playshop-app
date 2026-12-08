import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';

/// Heure du jour, sinon date courte.
String messageTime(BuildContext context, DateTime when) {
  final locale = Localizations.localeOf(context).languageCode;
  final t = when.toLocal();
  final now = DateTime.now();
  final today = t.year == now.year && t.month == now.month && t.day == now.day;
  return today
      ? DateFormat.Hm(locale).format(t)
      : DateFormat.MMMd(locale).format(t);
}

/// Une conversation en carte arrondie (maquette 16).
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
    this.onLongPress,
    this.selected = false,
  });

  final Conversation conversation;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = conversation;
    final unread = c.unreadCount > 0;
    final lastLine = c.lastText.isEmpty && c.lastHasMedia
        ? l10n.chatImageLabel
        : c.lastText;
    final radius = BorderRadius.circular(22);

    return Semantics(
      button: true,
      label: [
        c.peer.name,
        lastLine,
        if (unread) l10n.messagesUnreadCount(c.unreadCount),
      ].join(', '),
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF211C52) : PsBrand.fieldFill,
            borderRadius: radius,
            border: Border.all(
              color: selected || unread
                  ? PsBrand.fieldBorderFocus
                  : PsBrand.fieldBorder,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            onSecondaryTap: onLongPress,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 14,
                children: [
                  FeedAvatar(
                    name: c.peer.name,
                    url: c.peer.avatarUrl,
                    size: 56,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          c.peer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          lastLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: unread
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: unread ? Colors.white : PsBrand.bodyText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 8,
                    children: [
                      Text(
                        messageTime(context, c.updatedAt),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: PsBrand.bodyText,
                        ),
                      ),
                      if (unread)
                        Container(
                          constraints: const BoxConstraints(minWidth: 26),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF7B3FE4),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            c.unreadCount > 99 ? '99+' : '${c.unreadCount}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 26),
                    ],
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
