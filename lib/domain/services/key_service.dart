import 'package:momi/core/utils/logger.dart';
import 'package:momi/data/api/mimo_api_client.dart';
import 'package:momi/data/repositories/key_repository.dart';

class KeyService {
  KeyService(this._keyRepo, this._apiClient);

  final KeyRepository _keyRepo;
  final MimoApiClient _apiClient;

  Future<String?> getApiKey() => _keyRepo.getApiKey();

  Future<bool> hasApiKey() => _keyRepo.hasApiKey();

  Future<bool> validateAndSave(String key) async {
    AppLogger.info('KeyService.validateAndSave: starting validation');
    final isValid = await _apiClient.validateKey(key);
    AppLogger.info('KeyService.validateAndSave: isValid=$isValid');

    if (isValid) {
      AppLogger.info('KeyService.validateAndSave: saving key');
      await _keyRepo.saveApiKey(key);
      AppLogger.info('KeyService.validateAndSave: key saved');
    }
    return isValid;
  }

  Future<void> deleteKey() => _keyRepo.deleteApiKey();
}
