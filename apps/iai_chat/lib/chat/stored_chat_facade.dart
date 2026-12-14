import 'chat_facade.dart';
import 'chat_history_store.dart';
import 'chat_snapshot.dart';
import 'fake_chat_facade.dart';

/// Garde l'historique sur le téléphone. Les écrans parlent toujours à [ChatFacade].
class StoredChatFacade implements ChatFacade {
  StoredChatFacade({required FakeChatFacade inner, required this.store})
    : _inner = inner;

  final FakeChatFacade _inner;
  final ChatHistoryStore store;
  Future<void>? _loading;

  @override
  Stream<ChatSnapshot> watch() async* {
    await _ensureLoaded();
    yield* _inner.watch().asyncMap((snapshot) async {
      await store.write(snapshot);
      return snapshot;
    });
  }

  @override
  Future<void> send({
    required String conversationId,
    required String text,
  }) async {
    await _ensureLoaded();
    await _inner.send(conversationId: conversationId, text: text);
  }

  Future<void> _ensureLoaded() {
    return _loading ??= _load();
  }

  Future<void> _load() async {
    final saved = await store.read();
    if (saved != null) _inner.restore(saved);
  }
}
