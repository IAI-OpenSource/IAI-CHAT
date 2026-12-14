import 'chat_snapshot.dart';

/// Ce qu'un écran a le droit de demander. Pas de radio, pas de réseau, pas de crypto.
abstract class ChatFacade {
  Stream<ChatSnapshot> watch();

  Future<void> send({required String conversationId, required String text});
}
