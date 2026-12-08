import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/messaging/data/conversation_filter.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_filters.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_search_field.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_tile.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/messaging_notice.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_actions_sheet.dart';

/// Liste des conversations : titre, recherche, filtres et cartes (maquette 16).
/// [selectedId] met en évidence la conversation ouverte à droite.
class ConversationListPane extends ConsumerWidget {
  const ConversationListPane({
    super.key,
    required this.selectedId,
    required this.onOpen,
  });

  final String? selectedId;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final searching = ref.watch(conversationQueryProvider).trim().isNotEmpty;
    final onlyUnread =
        ref.watch(conversationFilterProvider) == ConversationFilter.unread;

    final body = ref
        .watch(conversationsProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => e is MessagingUnavailable
              ? MessagingNotice(
                  title: l10n.messagesUnavailableTitle,
                  body: l10n.messagesUnavailableBody,
                )
              : MessagingNotice(
                  title: l10n.messagesError,
                  body: '',
                  retryLabel: l10n.actionRetry,
                  onRetry: () => ref.invalidate(conversationsProvider),
                ),
          data: (list) {
            if (list.isEmpty) {
              final filtered = searching || onlyUnread;
              return MessagingNotice(
                title: filtered
                    ? l10n.messagesNoResults
                    : l10n.messagesEmptyTitle,
                body: filtered ? '' : l10n.messagesEmptyBody,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                if (i == list.length - 1) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => ref.read(conversationsProvider.notifier).loadMore(),
                  );
                }
                final c = list[i];
                return ConversationTile(
                  key: ValueKey(c.id),
                  conversation: c,
                  selected: c.id == selectedId,
                  onTap: () => onOpen(c.id),
                  onLongPress: () => showConversationActions(context, ref, c),
                );
              },
            );
          },
        );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Row(
                spacing: 8,
                children: [
                  const PsIcon(PsIconName.playshopMark, size: 26),
                  Text(
                    l10n.appName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.messagesTitle,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l10n.messagesNew,
                    excludeSemantics: true,
                    child: Material(
                      color: Colors.transparent,
                      child: Ink(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: PsBrand.vivid,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => showComingSoon(context),
                          child: const Icon(
                            Icons.edit_square,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: ConversationSearchField(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConversationFilters(),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }
}
