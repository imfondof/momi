import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:momi/core/errors/app_exception.dart';
import 'package:momi/core/utils/logger.dart';

class KeyRepository {
  KeyRepository(this._storage);

  final FlutterSecureStorage _storage;

  static const _apiKeyKey = 'mimo_api_key';

  Future<String?> getApiKey() async {
    try {
      return await _storage.read(key: _apiKeyKey);
    } catch (e) {
      AppLogger.error('Failed to read API key', error: e);
      throw const StorageException('读取 API Key 失败');
    }
  }

  Future<void> saveApiKey(String key) async {
    try {
      await _storage.write(key: _apiKeyKey, value: key);
    } catch (e) {
      AppLogger.error('Failed to save API key', error: e);
      throw const StorageException('保存 API Key 失败');
    }
  }

  Future<void> deleteApiKey() async {
    try {
      await _storage.delete(key: _apiKeyKey);
    } catch (e) {
      AppLogger.error('Failed to delete API key', error: e);
      throw const StorageException('删除 API Key 失败');
    }
  }

  Future<bool> hasApiKey() async {
    final key = await getApiKey();
    return key != null && key.isNotEmpty;
  }
}
