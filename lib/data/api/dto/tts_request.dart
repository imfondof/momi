class TtsRequest {
  const TtsRequest({
    required this.text,
    this.voice = 'mimo_default',
    this.format = 'wav',
  });

  final String text;
  final String voice;
  final String format;
}
