import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/messaging/data/chat_controller.dart';
import 'package:playshop_app/features/messaging/data/messaging_providers.dart';
import 'package:playshop_app/features/messaging/domain/messaging_repository.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/blur_band.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_composer.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_header.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/chat_offer_card.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/message_bubble.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/messaging_notice.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/size_reporter.dart';

/// Une conversation (maquette 17), sans page autour : utilisable plein écran
/// (téléphone) ou dans le panneau de droite (tablette, ordinateur).
class ConversationView extends ConsumerStatefulWidget {
  const ConversationView({
    super.key,
    required this.conversationId,
    this.onBack,
  });

  final String conversationId;

  /// Nul dans le panneau de droite : pas de bouton retour.
  final VoidCallback? onBack;

  @override
  ConsumerState<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends ConsumerState<ConversationView> {
  /// Hauteur de l'en-tête flottant : les messages commencent juste dessous.
  final _headerHeight = ValueNotifier<double>(0);

  String get _id => widget.conversationId;

  @override
  void dispose() {
    _headerHeight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final conversation = ref.watch(conversationProvider(_id));
    final chat = ref.watch(chatProvider(_id));
    final controller = ref.read(chatProvider(_id).notifier);
    final me = ref.watch(myProfileProvider).value;

    final peer = conversation.value?.peer;
    final offer = conversation.value?.offer;

    final peerAvatar = FeedAvatar(
      name: peer?.name ?? '',
      url: peer?.avatarUrl,
      size: 38,
    );
    final myAvatar = FeedAvatar(
      name: me?.displayName ?? '',
      bytes: me?.avatarBytes,
      url: me?.avatarUrl,
      size: 38,
    );

    Widget messages(double top) => chat.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: EdgeInsets.only(top: top),
        child: e is MessagingUnavailable
            ? MessagingNotice(
                title: l10n.messagesUnavailableTitle,
                body: l10n.messagesUnavailableBody,
              )
            : MessagingNotice(
                title: l10n.messagesError,
                body: '',
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(chatProvider(_id)),
              ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(top: top),
            child: MessagingNotice(title: l10n.chatEmpty, body: ''),
          );
        }
        // La conversation commence en haut et descend, comme WhatsApp.
        return Align(
          alignment: Alignment.topCenter,
          child: ListView.separated(
            reverse: true,
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(14, top + 12, 14, 12),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) {
              if (i == list.length - 1) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => controller.loadMore(),
                );
              }
              final m = list[i];
              return MessageBubble(
                key: ValueKey(m.clientId),
                message: m,
                avatar: m.mine ? myAvatar : peerAvatar,
                onRetry: () => controller.retry(m.clientId),
              );
            },
          ),
        );
      },
    );

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ValueListenableBuilder<double>(
                  valueListenable: _headerHeight,
                  builder: (_, top, _) => messages(top),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SizeReporter(
                  onHeight: (h) => _headerHeight.value = h,
                  child: Column(
                    children: [
                      BlurBand(
                        child: ChatHeader(peer: peer, onBack: widget.onBack),
                      ),
                      if (offer != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                          child: ChatOfferCard(offer: offer),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        ChatComposer(onSend: controller.send),
      ],
    );
  }
}
