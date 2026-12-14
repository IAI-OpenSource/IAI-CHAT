import 'dart:convert';
import 'dart:io';

import 'chat_history_store.dart';
import 'chat_snapshot.dart';
import 'conversation.dart';
import 'delivery_state.dart';
import 'message.dart';

class FileChatHistoryStore implements ChatHistoryStore {
  FileChatHistoryStore(this.file);

  final File file;

  @override
  Future<ChatSnapshot?> read() async {
    if (!file.existsSync()) return null;
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map || decoded['version'] != 1) {
      throw const FormatException('historique illisible');
    }
    final conversations = [
      for (final raw in decoded['conversations'] as List)
        Conversation(
          id: raw['id'] as String,
          kind: ConversationKind.values.byName(raw['kind'] as String),
          title: raw['title'] as String,
        ),
    ];
    final messages = <String, List<ChatMessage>>{
      for (final conversation in conversations) conversation.id: [],
    };
    for (final raw in decoded['messages'] as List) {
      final message = ChatMessage(
        id: raw['id'] as String,
        conversationId: raw['conversationId'] as String,
        author: raw['author'] as String,
        text: raw['text'] as String,
        sentAt: DateTime.parse(raw['sentAt'] as String),
        state: DeliveryState.values.byName(raw['state'] as String),
        mine: raw['mine'] as bool,
      );
      messages[message.conversationId]!.add(message);
    }
    return ChatSnapshot(
      conversations: conversations,
      messagesByConversation: messages,
    );
  }

  @override
  Future<void> write(ChatSnapshot snapshot) async {
    final payload = {
      'version': 1,
      'conversations': [
        for (final conversation in snapshot.conversations)
          {
            'id': conversation.id,
            'kind': conversation.kind.name,
            'title': conversation.title,
          },
      ],
      'messages': [
        for (final conversation in snapshot.conversations)
          for (final message in snapshot.messagesOf(conversation.id))
            {
              'id': message.id,
              'conversationId': message.conversationId,
              'author': message.author,
              'text': message.text,
              'sentAt': message.sentAt.toUtc().toIso8601String(),
              'state': message.state.name,
              'mine': message.mine,
            },
      ],
    };
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(payload), flush: true);
    await temporary.rename(file.path);
  }
}
