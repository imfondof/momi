import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/settings_repository.dart';
import 'package:momi/features/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:momi/features/conversation_list/bloc/conversation_list_event.dart';
import 'package:momi/features/conversation_list/bloc/conversation_list_state.dart';
import 'package:momi/features/conversation_list/widgets/conversation_tile.dart';

class ConversationListScreen extends StatelessWidget {
  const ConversationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ConversationListBloc(
        getIt<ConversationRepository>(),
        getIt<SettingsRepository>(),
      )..add(LoadConversations()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('魔米'),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => context.push('/settings'),
            ),
          ],
        ),
        body: BlocBuilder<ConversationListBloc, ConversationListState>(
          builder: (context, state) {
            return state.when(
              initial: () => const SizedBox.shrink(),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (message) => Center(child: Text(message)),
              loaded: (conversations) {
                if (conversations.isEmpty) {
                  return const Center(child: Text('还没有对话，点击右下角开始'));
                }
                return ListView.builder(
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final conversation = conversations[index];
                    return ConversationTile(
                      conversation: conversation,
                      onTap: () => context.push('/chat/${conversation.id}'),
                      onDelete: () => context
                          .read<ConversationListBloc>()
                          .add(DeleteConversation(conversation.id)),
                    );
                  },
                );
              },
            );
          },
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              onPressed: () async {
                final bloc = context.read<ConversationListBloc>();
                bloc.add(CreateConversation());
                // Wait briefly for creation, then navigate
                await Future.delayed(const Duration(milliseconds: 100));
                final state = bloc.state;
                state.maybeWhen(
                  loaded: (conversations) {
                    if (conversations.isNotEmpty) {
                      if (context.mounted) {
                        context.push('/chat/${conversations.first.id}');
                      }
                    }
                  },
                  orElse: () {},
                );
              },
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }
}
