import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:momi/data/api/mimo_api_client.dart';
import 'package:momi/data/api/openai_mimo_client.dart';
import 'package:momi/data/database/app_database.dart';
import 'package:momi/data/database/daos/conversation_dao.dart';
import 'package:momi/data/database/daos/message_dao.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/key_repository.dart';
import 'package:momi/data/repositories/message_repository.dart';
import 'package:momi/data/repositories/settings_repository.dart';
import 'package:momi/domain/enums/api_format.dart';
import 'package:momi/domain/services/chat_service.dart';
import 'package:momi/domain/services/key_service.dart';
import 'package:momi/domain/services/tts_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // External dependencies
  await Hive.initFlutter();
  getIt.registerSingleton<FlutterSecureStorage>(
    const FlutterSecureStorage(
      mOptions: MacOsOptions(useDataProtectionKeyChain: false),
    ),
  );
  getIt.registerSingleton<AppDatabase>(AppDatabase());

  // Settings (must init before others that depend on it)
  final settingsRepo = SettingsRepository();
  await settingsRepo.init();
  getIt.registerSingleton<SettingsRepository>(settingsRepo);

  // DAOs
  getIt.registerSingleton<ConversationDao>(getIt<AppDatabase>().conversationDao);
  getIt.registerSingleton<MessageDao>(getIt<AppDatabase>().messageDao);

  // Repositories
  getIt.registerSingleton<KeyRepository>(KeyRepository(getIt()));
  getIt.registerSingleton<ConversationRepository>(ConversationRepository(getIt()));
  getIt.registerSingleton<MessageRepository>(MessageRepository(getIt()));

  // API Client (initialize with persisted key if present)
  final persistedKey = await getIt<KeyRepository>().getApiKey() ?? '';
  getIt.registerLazySingleton<MimoApiClient>(() {
    return OpenAiMimoClient(apiKey: persistedKey);
  });

  // Services
  getIt.registerSingleton<ChatService>(ChatService(getIt(), getIt(), getIt()));
  getIt.registerSingleton<KeyService>(KeyService(getIt(), getIt()));
  getIt.registerSingleton<TtsService>(TtsService(getIt()));
}

/// Recreate the API client with the actual key (called after key is loaded/changed)
void resetApiClient(String apiKey, {ApiFormat format = ApiFormat.openai}) {
  if (getIt.isRegistered<ChatService>()) {
    getIt.unregister<ChatService>();
  }
  if (getIt.isRegistered<KeyService>()) {
    getIt.unregister<KeyService>();
  }
  if (getIt.isRegistered<TtsService>()) {
    getIt.unregister<TtsService>();
  }
  if (getIt.isRegistered<MimoApiClient>()) {
    getIt.unregister<MimoApiClient>();
  }

  getIt.registerLazySingleton<MimoApiClient>(() {
    return OpenAiMimoClient(apiKey: apiKey);
  });
  getIt.registerSingleton<ChatService>(ChatService(getIt(), getIt(), getIt()));
  getIt.registerSingleton<KeyService>(KeyService(getIt(), getIt()));
  getIt.registerSingleton<TtsService>(TtsService(getIt()));
}
