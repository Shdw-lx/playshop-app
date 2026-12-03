import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Conversation ouverte dans le panneau de droite (tablette, ordinateur).
class SelectedConversationNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? id) => state = id;
}

final selectedConversationProvider =
    NotifierProvider<SelectedConversationNotifier, String?>(
      SelectedConversationNotifier.new,
    );
