import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';
import 'package:playshop_app/features/messaging/data/selected_conversation.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/conversation_view.dart';
import 'package:playshop_app/features/messaging/presentation/widgets/messaging_backdrop.dart';

/// Route d'une conversation. Téléphone : plein écran. Grand écran : on bascule
/// sur la vue en deux panneaux, avec cette conversation sélectionnée.
class ConversationPage extends ConsumerWidget {
  const ConversationPage({super.key, required this.conversationId});

  final String conversationId;

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.messaging);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ScreenSize.of(context).hasTwoPanes) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ref.read(selectedConversationProvider.notifier).set(conversationId);
        context.go(AppRoutes.messaging);
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: MessagingBackdrop(
        child: ConversationView(
          conversationId: conversationId,
          onBack: () => _close(context),
        ),
      ),
    );
  }
}
