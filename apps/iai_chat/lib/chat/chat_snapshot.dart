import 'conversation.dart';
import 'message.dart';

class ChatSnapshot {
  const ChatSnapshot({
    required this.conversations,
    required this.messagesByConversation,
  });

  final List<Conversation> conversations;
  final Map<String, List<ChatMessage>> messagesByConversation;

  List<ChatMessage> messagesOf(String conversationId) {
    return messagesByConversation[conversationId] ?? const [];
  }
}
