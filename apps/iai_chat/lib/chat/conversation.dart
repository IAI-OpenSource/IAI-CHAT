enum ConversationKind { general, private }

class Conversation {
  const Conversation({
    required this.id,
    required this.kind,
    required this.title,
  });

  /// La salle publique unique.
  static const generalId = 'general';

  final String id;
  final ConversationKind kind;
  final String title;
}
