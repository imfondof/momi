import 'package:hive_flutter/hive_flutter.dart';
import 'package:momi/core/constants/model_constants.dart';
import 'package:momi/domain/enums/api_format.dart';

class SettingsRepository {
  static const _boxName = 'settings';
  static const _themeKey = 'theme_mode';
  static const _modelKey = 'selected_model';
  static const _thinkingKey = 'thinking_enabled';
  static const _apiFormatKey = 'api_format';
  static const _temperatureKey = 'temperature';
  static const _maxTokensKey = 'max_tokens';

  late Box<dynamic> _box;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  // Theme
  String getThemeMode() => _box.get(_themeKey, defaultValue: 'system') as String;
  Future<void> setThemeMode(String mode) => _box.put(_themeKey, mode);

  // Model
  MimoModelId getSelectedModel() {
    final id = _box.get(_modelKey, defaultValue: MimoModelId.mimoV2_5Pro.modelId) as String;
    return MimoModelId.values.firstWhere(
      (m) => m.modelId == id,
      orElse: () => MimoModelId.mimoV2_5Pro,
    );
  }

  Future<void> setSelectedModel(MimoModelId model) => _box.put(_modelKey, model.modelId);

  // Thinking
  bool getThinkingEnabled() => _box.get(_thinkingKey, defaultValue: true) as bool;
  Future<void> setThinkingEnabled(bool enabled) => _box.put(_thinkingKey, enabled);

  // API Format
  ApiFormat getApiFormat() {
    final value = _box.get(_apiFormatKey, defaultValue: ApiFormat.openai.value) as String;
    return ApiFormat.fromValue(value);
  }

  Future<void> setApiFormat(ApiFormat format) => _box.put(_apiFormatKey, format.value);

  // Temperature
  double? getTemperature() => _box.get(_temperatureKey) as double?;
  Future<void> setTemperature(double? value) => _box.put(_temperatureKey, value);

  // Max tokens
  int? getMaxTokens() => _box.get(_maxTokensKey) as int?;
  Future<void> setMaxTokens(int? value) => _box.put(_maxTokensKey, value);
}
