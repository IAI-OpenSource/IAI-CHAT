import 'package:flutter_test/flutter_test.dart';
import 'package:iai_chat/chat/chat.dart';
import 'package:iai_chat/main.dart';

void main() {
  test('send ends on the direct state', () async {
    final chat = FakeChatFacade();
    final seen = <DeliveryState>[];
    final subscription = chat.watch().listen((snapshot) {
      final mine = snapshot.messagesOf('private').where((message) => message.mine);
      if (mine.isNotEmpty) seen.add(mine.last.state);
    });
    await Future<void>.delayed(Duration.zero);

    await chat.send(conversationId: 'private', text: '  salut  ');

    expect(seen, [DeliveryState.pending, DeliveryState.direct]);
    final snapshot = await chat.watch().first;
    expect(snapshot.messagesOf('private').last.text, 'salut');
    await subscription.cancel();
  });

  test('blank message and unknown conversation are refused', () async {
    final chat = FakeChatFacade();
    expect(
      () => chat.send(conversationId: 'private', text: '   '),
      throwsArgumentError,
    );
    expect(
      () => chat.send(conversationId: 'absente', text: 'salut'),
      throwsArgumentError,
    );
  });

  testWidgets('home lists the fake conversations', (tester) async {
    await tester.pumpWidget(IaiChatApp(chat: FakeChatFacade()));
    await tester.pump();

    expect(find.text('Chat général'), findsOneWidget);
    expect(find.text('Message privé'), findsOneWidget);
    expect(find.text('Salle publique'), findsOneWidget);
  });
}
