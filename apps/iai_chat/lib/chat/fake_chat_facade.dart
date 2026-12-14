import 'dart:async';

import 'chat_facade.dart';
import 'chat_snapshot.dart';
import 'conversation.dart';
import 'delivery_state.dart';
import 'message.dart';

/// Données factices, pour que les écrans avancent avant le routeur.
class FakeChatFacade implements ChatFacade {
  FakeChatFacade({
    this.deliveryDelay = Duration.zero,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _conversations = const [
      Conversation(
        id: Conversation.generalId,
        kind: ConversationKind.general,
        title: 'Chat général',
      ),
      Conversation(
        id: _privateId,
        kind: ConversationKind.private,
        title: 'Message privé',
      ),
    ];
    _messages = {
      Conversation.generalId: [
        ChatMessage(
          id: 'm0',
          conversationId: Conversation.generalId,
          author: 'IAI',
          text: 'Bienvenue sur IAI-CHAT',
          sentAt: _clock(),
          state: DeliveryState.direct,
          mine: false,
        ),
      ],
      _privateId: const [],
    };
  }

  static const _privateId = 'private';

  final Duration deliveryDelay;
  final DateTime Function() _clock;
  final List<void Function()> _pushers = [];
  late List<Conversation> _conversations;
  late Map<String, List<ChatMessage>> _messages;
  var _nextId = 1;

  @override
  Stream<ChatSnapshot> watch() {
    late StreamController<ChatSnapshot> controller;
    late void Function() push;
    push = () {
      if (!controller.isClosed) controller.add(_snapshot());
    };
    controller = StreamController<ChatSnapshot>(
      sync: true,
      onListen: () {
        _pushers.add(push);
        push();
      },
      onCancel: () => _pushers.remove(push),
    );
    return controller.stream;
  }

  @override
  Future<void> send({
    required String conversationId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(text, 'text', 'message vide');
    }
    if (!_messages.containsKey(conversationId)) {
      throw ArgumentError.value(conversationId, 'conversationId', 'inconnue');
    }

    final message = ChatMessage(
      id: 'm${_nextId++}',
      conversationId: conversationId,
      author: 'moi',
      text: trimmed,
      sentAt: _clock(),
      state: DeliveryState.pending,
      mine: true,
    );
    _messages[conversationId] = [..._messages[conversationId]!, message];
    _publish();

    if (deliveryDelay > Duration.zero) {
      await Future<void>.delayed(deliveryDelay);
    }
    _replace(message.copyWith(state: DeliveryState.direct));
    _publish();
  }

  void restore(ChatSnapshot snapshot) {
    _conversations = [
      for (final conversation in snapshot.conversations)
        Conversation(
          id: conversation.id,
          kind: conversation.kind,
          title: conversation.title,
        ),
    ];
    _messages = {
      for (final conversation in _conversations)
        conversation.id: [...snapshot.messagesOf(conversation.id)],
    };
    var nextId = 1;
    for (final messages in _messages.values) {
      for (final message in messages) {
        final match = RegExp(r'^m(\d+)$').firstMatch(message.id);
        if (match == null) continue;
        final candidate = int.parse(match.group(1)!) + 1;
        if (candidate > nextId) nextId = candidate;
      }
    }
    _nextId = nextId;
    _publish();
  }

  void _replace(ChatMessage message) {
    final list = _messages[message.conversationId]!;
    _messages[message.conversationId] = [
      for (final current in list)
        if (current.id == message.id) message else current,
    ];
  }

  ChatSnapshot _snapshot() {
    return ChatSnapshot(
      conversations: List.unmodifiable(_conversations),
      messagesByConversation: {
        for (final entry in _messages.entries)
          entry.key: List.unmodifiable(entry.value),
      },
    );
  }

  void _publish() {
    for (final push in List<void Function()>.of(_pushers)) {
      push();
    }
  }
}
