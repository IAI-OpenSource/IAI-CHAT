import 'chat_snapshot.dart';

abstract class ChatHistoryStore {
  Future<ChatSnapshot?> read();

  Future<void> write(ChatSnapshot snapshot);
}
