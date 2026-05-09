sealed class KeySetupEvent {}

class ValidateAndSaveKey extends KeySetupEvent {
  ValidateAndSaveKey(this.key);
  final String key;
}

class CheckExistingKey extends KeySetupEvent {}
