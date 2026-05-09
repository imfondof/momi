import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/message_repository.dart';
import 'package:momi/data/repositories/settings_repository.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/domain/enums/message_role.dart';
import 'package:momi/domain/models/conversation.dart';
import 'package:momi/domain/models/message.dart';
import 'package:momi/domain/services/chat_service.dart';
import 'package:momi/features/chat/bloc/chat_bloc.dart';
import 'package:momi/features/chat/bloc/chat_event.dart';
import 'package:momi/features/chat/bloc/chat_state.dart';
import 'package:momi/features/chat/widgets/message_bubble.dart';
import 'package:momi/features/chat/widgets/message_input_bar.dart';
import 'package:momi/features/chat/widgets/model_selector_sheet.dart';
import 'package:uuid/uuid.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(conversationId),
      create: (_) => ChatBloc(
        chatService: getIt<ChatService>(),
        messageRepo: getIt<MessageRepository>(),
        conversationRepo: getIt<ConversationRepository>(),
        conversationId: conversationId,
      )..add(LoadMessages()),
      child: _ChatView(conversationId: conversationId),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView({required this.conversationId});

  final String conversationId;

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _scrollController = ScrollController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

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

  Future<void> _handleCreateConversationPressed() async {
    final conversationRepo = getIt<ConversationRepository>();
    final messageRepo = getIt<MessageRepository>();
    final conversation = await conversationRepo.getById(widget.conversationId);
    final messages = await messageRepo.getByConversation(widget.conversationId);
    final isBlankNewConversation = conversation.title == '新对话' && messages.isEmpty;

    if (isBlankNewConversation) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已经在新对话了')),
      );
      return;
    }

    await _createAndOpenConversation();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openConversation(String id) {
    if (id == widget.conversationId) return;
    context.go('/chat/$id');
  }

  Future<void> _renameConversation(Conversation conversation) async {
    var draftTitle = conversation.title;
    final newTitle = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('重命名对话'),
          content: TextFormField(
            initialValue: conversation.title,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: '输入新标题',
            ),
            onChanged: (value) => draftTitle = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(draftTitle.trim()),
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
    if (newTitle == null || newTitle.isEmpty || newTitle == conversation.title) return;
    await getIt<ConversationRepository>().updateTitle(conversation.id, newTitle);
  }

  Future<void> _deleteConversation(Conversation conversation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('删除对话'),
          content: const Text('确认删除这个对话吗？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    await getIt<ConversationRepository>().delete(conversation.id);
    if (!mounted) return;

    if (conversation.id == widget.conversationId) {
      await _createAndOpenConversation();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state.maybeWhen(
          loaded: (_, _, _, _, _) => true,
          orElse: () => false,
        )) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
              );
            }
          });
        }
      },
      builder: (context, state) {
        return Scaffold(
          key: _scaffoldKey,
          drawer: _HistoryDrawer(
            currentConversationId: widget.conversationId,
            onSelectConversation: _openConversation,
            onRenameConversation: _renameConversation,
            onDeleteConversation: _deleteConversation,
          ),
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.auto_awesome),
              tooltip: '历史对话',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            title: StreamBuilder<List<Conversation>>(
              stream: getIt<ConversationRepository>().watchAll(),
              builder: (context, snapshot) {
                final title = _resolveTitle(snapshot.data, state, widget.conversationId);
                return Text(title);
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: '新建对话',
                onPressed: _handleCreateConversationPressed,
              ),
            ],
          ),
          body: state.when(
            initial: () => const SizedBox.shrink(),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (message) => Center(child: Text(message)),
            loaded: (messages, isGenerating, streamingContent, streamingReasoning, config) {
              return Column(
                children: [
                  Expanded(
                    child: messages.isEmpty && !isGenerating
                        ? const Center(child: Text('开始对话吧'))
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: messages.length + (isGenerating ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index < messages.length) {
                                return MessageBubble(message: messages[index]);
                              }
                              final streamingAssistant = Message(
                                id: '__streaming__',
                                conversationId: widget.conversationId,
                                role: MessageRole.assistant,
                                content: streamingContent,
                                reasoningContent: streamingReasoning.isNotEmpty
                                    ? streamingReasoning
                                    : null,
                                createdAt: DateTime.now(),
                              );
                              return MessageBubble(
                                message: streamingAssistant,
                                isStreaming: true,
                              );
                            },
                          ),
                  ),
                  MessageInputBar(
                    isGenerating: isGenerating,
                    onSend: (text) {
                      context.read<ChatBloc>().add(SendMessage(text));
                    },
                    onStop: () {
                      context.read<ChatBloc>().add(StopGeneration());
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => context.read<ChatBloc>().add(ToggleThinking()),
                            icon: Icon(
                              config.thinkingEnabled
                                  ? Icons.psychology
                                  : Icons.psychology_outlined,
                              size: 18,
                            ),
                            label: Text(config.thinkingEnabled ? '思考模式: 开' : '思考模式: 关'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (_) => ModelSelectorSheet(
                                  currentModel: config.model,
                                  onSelected: (model) {
                                    context.read<ChatBloc>().add(ChangeModel(model.modelId));
                                  },
                                ),
                              );
                            },
                            icon: const Icon(Icons.swap_horiz, size: 18),
                            label: const Text('切换模型'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  String _resolveTitle(
    List<Conversation>? conversations,
    ChatState state,
    String conversationId,
  ) {
    String? currentTitle;
    if (conversations != null) {
      for (final conversation in conversations) {
        if (conversation.id == conversationId) {
          currentTitle = conversation.title;
          break;
        }
      }
    }
    final completedRound = state.maybeWhen(
      loaded: (messages, _, _, _, _) {
        final hasUser = messages.any((m) => m.role == MessageRole.user);
        final hasAssistant = messages.any((m) => m.role == MessageRole.assistant);
        return hasUser && hasAssistant;
      },
      orElse: () => false,
    );
    if (completedRound && currentTitle != null && currentTitle.isNotEmpty) {
      return currentTitle;
    }
    return '对话';
  }
}

class _HistoryDrawer extends StatelessWidget {
  const _HistoryDrawer({
    required this.currentConversationId,
    required this.onSelectConversation,
    required this.onRenameConversation,
    required this.onDeleteConversation,
  });

  final String currentConversationId;
  final void Function(String id) onSelectConversation;
  final Future<void> Function(Conversation conversation) onRenameConversation;
  final Future<void> Function(Conversation conversation) onDeleteConversation;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const ListTile(
              title: Text('历史对话'),
            ),
            Expanded(
              child: StreamBuilder<List<Conversation>>(
                stream: getIt<ConversationRepository>().watchAll(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final conversations = snapshot.data!;
                  if (conversations.isEmpty) {
                    return const Center(child: Text('暂无历史对话'));
                  }
                  return ListView.builder(
                    itemCount: conversations.length,
                    itemBuilder: (context, index) {
                      final conversation = conversations[index];
                      final selected = conversation.id == currentConversationId;
                      return ListTile(
                        selected: selected,
                        title: Text(
                          conversation.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          if (!selected) {
                            onSelectConversation(conversation.id);
                          }
                        },
                        onLongPress: () async {
                          final action = await showModalBottomSheet<String>(
                            context: context,
                            builder: (context) {
                              return SafeArea(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.edit),
                                      title: const Text('重命名'),
                                      onTap: () => Navigator.of(context).pop('rename'),
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.delete_outline),
                                      title: const Text('删除'),
                                      onTap: () => Navigator.of(context).pop('delete'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );

                          if (action == 'rename') {
                            await onRenameConversation(conversation);
                          } else if (action == 'delete') {
                            await onDeleteConversation(conversation);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.push('/settings');
                      },
                      icon: const Icon(Icons.settings),
                      label: const Text('设置'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
