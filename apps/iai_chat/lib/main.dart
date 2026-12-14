import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'chat/chat.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final directory = await getApplicationDocumentsDirectory();
  final store = FileChatHistoryStore(
    File('${directory.path}/historique_chat.json'),
  );
  runApp(
    IaiChatApp(
      chat: StoredChatFacade(inner: FakeChatFacade(), store: store),
    ),
  );
}

class IaiChatApp extends StatelessWidget {
  const IaiChatApp({super.key, required this.chat});

  final ChatFacade chat;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IAI-CHAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
        useMaterial3: true,
      ),
      home: HomePage(chat: chat),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.chat});

  final ChatFacade chat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('IAI-CHAT')),
      body: StreamBuilder<ChatSnapshot>(
        stream: chat.watch(),
        builder: (context, snapshot) {
          final conversations = snapshot.data?.conversations ?? const [];
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'IAI-CHAT',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Les écrans parlent à ChatFacade. '
                'Cette liste vient de la version factice.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              for (final conversation in conversations)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(conversation.title),
                  subtitle: Text(
                    conversation.kind == ConversationKind.general
                        ? 'Salle publique'
                        : 'Privé',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
