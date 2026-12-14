import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:iai_chat/chat/chat.dart';

void main() {
  test('a sent message is still there after a restart', () async {
    final file = File(
      '${Directory.systemTemp.path}/historique_${DateTime.now().microsecondsSinceEpoch}.json',
    );
    final store = FileChatHistoryStore(file);
    final first = StoredChatFacade(inner: FakeChatFacade(), store: store);
    final saved = first.watch().firstWhere((snapshot) {
      final mine = snapshot.messagesOf('private').where((message) => message.mine);
      return mine.isNotEmpty && mine.last.state == DeliveryState.direct;
    });

    await first.send(conversationId: 'private', text: 'salut');
    await saved;

    final second = StoredChatFacade(inner: FakeChatFacade(), store: store);
    final snapshot = await second.watch().first;

    expect(snapshot.messagesOf('private').single.text, 'salut');
    expect(snapshot.messagesOf('private').single.state, DeliveryState.direct);
    expect(snapshot.messagesOf(Conversation.generalId).single.text, 'Bienvenue sur IAI-CHAT');
    await file.delete();
  });
}