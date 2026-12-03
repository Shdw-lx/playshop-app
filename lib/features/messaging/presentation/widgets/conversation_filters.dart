import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/data/conversation_filter.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';

/// Pastilles « Tout » et « Non lus (n) » (maquette 16).
class ConversationFilters extends ConsumerWidget {
  const ConversationFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(conversationFilterProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final set = ref.read(conversationFilterProvider.notifier).set;

    return Row(
      spacing: 10,
      children: [
        _Chip(
          icon: Icons.chat_bubble_rounded,
          label: l10n.messagesFilterAll,
          selected: filter == ConversationFilter.all,
          onTap: () => set(ConversationFilter.all),
        ),
        _Chip(
          icon: Icons.mark_email_unread_outlined,
          label: l10n.messagesFilterUnread,
          badge: unread,
          selected: filter == ConversationFilter.unread,
          onTap: () => set(ConversationFilter.unread),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: selected ? PsBrand.vivid : null,
            color: selected ? null : PsBrand.fieldFill,
            border: selected ? null : Border.all(color: PsBrand.fieldBorder),
            borderRadius: radius,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(icon, size: 20, color: Colors.white),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (badge > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7B3FE4),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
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
