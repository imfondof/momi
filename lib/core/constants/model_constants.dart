enum MimoModelId {
  mimoV2_5Pro('mimo-v2.5-pro', 'MiMo V2.5 Pro', 131072, true),
  mimoV2_5('mimo-v2.5', 'MiMo V2.5', 32768, true),
  mimoV2Flash('mimo-v2-flash', 'MiMo V2 Flash', 65536, false),
  mimoV2Pro('mimo-v2-pro', 'MiMo V2 Pro', 131072, true),
  mimoV2Omni('mimo-v2-omni', 'MiMo V2 Omni', 32768, true),
  mimoV2_5Tts('mimo-v2.5-tts', 'MiMo V2.5 TTS', 8192, false),
  mimoV2Tts('mimo-v2-tts', 'MiMo V2 TTS', 8192, false);

  const MimoModelId(this.modelId, this.displayName, this.defaultMaxTokens, this.defaultThinkingEnabled);

  final String modelId;
  final String displayName;
  final int defaultMaxTokens;
  final bool defaultThinkingEnabled;

  bool get isTts => this == mimoV2_5Tts || this == mimoV2Tts;
  bool get isOmni => this == mimoV2Omni;
}

abstract class TtsVoices {
  static const List<String> v2_5Voices = [
    'mimo_default',
    '冰糖',
    '茉莉',
    '苏打',
    '白桦',
    'Mia',
    'Chloe',
    'Milo',
    'Dean',
  ];

  static const List<String> v2Voices = [
    'mimo_default',
    'default_en',
    'default_zh',
  ];

  static const String defaultVoice = 'mimo_default';
}
