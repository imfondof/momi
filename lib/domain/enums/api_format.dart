enum ApiFormat {
  openai('openai', 'OpenAI 兼容'),
  anthropic('anthropic', 'Anthropic 兼容');

  const ApiFormat(this.value, this.displayName);
  final String value;
  final String displayName;

  static ApiFormat fromValue(String value) {
    return ApiFormat.values.firstWhere(
      (f) => f.value == value,
      orElse: () => ApiFormat.openai,
    );
  }
}
