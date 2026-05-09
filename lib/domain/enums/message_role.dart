enum MessageRole {
  user('user'),
  assistant('assistant'),
  system('system'),
  developer('developer');

  const MessageRole(this.value);
  final String value;

  static MessageRole fromValue(String value) {
    return MessageRole.values.firstWhere(
      (r) => r.value == value,
      orElse: () => MessageRole.user,
    );
  }
}
