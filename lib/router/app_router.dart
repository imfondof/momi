import 'package:go_router/go_router.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/domain/services/key_service.dart';
import 'package:momi/features/chat/chat_entry_screen.dart';
import 'package:momi/features/chat/chat_screen.dart';
import 'package:momi/features/key_setup/key_setup_screen.dart';
import 'package:momi/features/settings/settings_screen.dart';

class AppRouter {
  static const keySetup = '/key-setup';
  static const chatEntry = '/';
  static const chat = '/chat/:id';
  static const settings = '/settings';

  static GoRouter create({required bool hasApiKey}) {
    return GoRouter(
      initialLocation: hasApiKey ? chatEntry : keySetup,
      routes: [
        GoRoute(
          path: keySetup,
          builder: (context, state) => const KeySetupScreen(),
        ),
        GoRoute(
          path: chatEntry,
          builder: (context, state) => const ChatEntryScreen(),
        ),
        GoRoute(
          path: chat,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ChatScreen(conversationId: id);
          },
        ),
        GoRoute(
          path: settings,
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
      redirect: (context, state) async {
        final currentHasKey = await getIt<KeyService>().hasApiKey();
        final isKeySetup = state.matchedLocation == keySetup;

        if (!currentHasKey && !isKeySetup) return keySetup;
        if (currentHasKey && isKeySetup) return chatEntry;
        return null;
      },
    );
  }
}
