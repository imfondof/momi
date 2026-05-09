import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/settings_repository.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/domain/models/conversation.dart';
import 'package:uuid/uuid.dart';

class ChatEntryScreen extends StatefulWidget {
  const ChatEntryScreen({super.key});

  @override
  State<ChatEntryScreen> createState() => _ChatEntryScreenState();
}

class _ChatEntryScreenState extends State<ChatEntryScreen> {
  late final Future<void> _initFuture = _createAndOpenConversation();

  Future<void> _createAndOpenConversation() async {
    final settingsRepo = getIt<SettingsRepository>();
    final conversationRepo = getIt<ConversationRepository>();

    final conversation = Conversation(
      id: const Uuid().v4(),
      title: '新对话',
      modelId: settingsRepo.getSelectedModel().modelId,
      thinkingEnabled: settingsRepo.getThinkingEnabled(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await conversationRepo.create(conversation);
    if (!mounted) return;
    context.go('/chat/${conversation.id}');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('创建新对话失败：${snapshot.error}'),
            ),
          );
        }
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
