import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/messaging/data/selected_conversation.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_list_pane.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_view.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/messaging_backdrop.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/messaging_notice.dart';
import 'package:playshop_app/shared/widgets/ps_two_pane.dart';

/// Messages (maquettes 16 et 17). Téléphone : la liste, puis la conversation
/// en plein écran. Tablette / ordinateur : liste à gauche, conversation à droite.
class MessagingPage extends ConsumerWidget {
  const MessagingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final size = ScreenSize.of(context);
    final wide = size.hasTwoPanes;
    final selected = ref.watch(selectedConversationProvider);

    final list = ConversationListPane(
      selectedId: wide ? selected : null,
      onOpen: (id) => wide
          ? ref.read(selectedConversationProvider.notifier).set(id)
          : context.push(AppRoutes.conversationPath(id)),
    );

    final detail = selected == null
        ? SafeArea(
            child: MessagingNotice(
              title: l10n.messagesSelectTitle,
              body: l10n.messagesSelectBody,
            ),
          )
        : ConversationView(key: ValueKey(selected), conversationId: selected);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsTwoPane(
        narrowShows: PsPane.primary,
        primaryWidth: size.isExpanded ? 420 : 340,
        primary: MessagingBackdrop(icons: false, child: SafeArea(child: list)),
        secondary: MessagingBackdrop(child: detail),
      ),
    );
  }
}
