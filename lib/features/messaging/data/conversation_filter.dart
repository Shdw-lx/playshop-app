import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConversationFilter { all, unread }

class ConversationFilterNotifier extends Notifier<ConversationFilter> {
  @override
  ConversationFilter build() => ConversationFilter.all;

  void set(ConversationFilter value) => state = value;
}

final conversationFilterProvider =
    NotifierProvider<ConversationFilterNotifier, ConversationFilter>(
      ConversationFilterNotifier.new,
    );
