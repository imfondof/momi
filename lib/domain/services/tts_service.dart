import 'dart:convert';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:momi/core/constants/model_constants.dart';
import 'package:momi/core/utils/logger.dart';
import 'package:momi/data/api/dto/tts_request.dart';
import 'package:momi/data/api/mimo_api_client.dart';

class TtsService {
  TtsService(this._apiClient);

  final MimoApiClient _apiClient;
  final AudioPlayer _player = AudioPlayer();

  Future<void> speak(String text, {String voice = TtsVoices.defaultVoice}) async {
    try {
      final base64Audio = await _apiClient.textToSpeech(TtsRequest(
        text: text,
        voice: voice,
        format: 'wav',
      ));

      // Decode base64 to temp file
      final bytes = base64Decode(base64Audio);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/tts_${DateTime.now().millisecondsSinceEpoch}.wav');
      await file.writeAsBytes(bytes);

      // Play audio
      await _player.setFilePath(file.path);
      await _player.play();
    } catch (e) {
      AppLogger.error('TTS failed', error: e);
      rethrow;
    }
  }

  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();
}
