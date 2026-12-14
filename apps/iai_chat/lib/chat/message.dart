import 'delivery_state.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.author,
    required this.text,
    required this.sentAt,
    required this.state,
    required this.mine,
  });

  final String id;
  final String conversationId;
  final String author;
  final String text;
  final DateTime sentAt;
  final DeliveryState state;
  final bool mine;

  ChatMessage copyWith({DeliveryState? state}) {
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      author: author,
      text: text,
      sentAt: sentAt,
      state: state ?? this.state,
      mine: mine,
    );
  }
}
