import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:momi/core/errors/app_exception.dart';
import 'package:momi/core/utils/logger.dart';
import 'package:momi/domain/services/key_service.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/features/key_setup/bloc/key_setup_event.dart';
import 'package:momi/features/key_setup/bloc/key_setup_state.dart';

class KeySetupBloc extends Bloc<KeySetupEvent, KeySetupState> {
  KeySetupBloc(this._keyService) : super(const KeySetupState.initial()) {
    on<CheckExistingKey>(_onCheckExistingKey);
    on<ValidateAndSaveKey>(_onValidateAndSaveKey);
  }

  final KeyService _keyService;

  Future<void> _onCheckExistingKey(
    CheckExistingKey event,
    Emitter<KeySetupState> emit,
  ) async {
    AppLogger.info('Checking for existing API key');
    final hasKey = await _keyService.hasApiKey();
    AppLogger.info('Has existing key: $hasKey');
    if (hasKey) {
      emit(const KeySetupState.hasExistingKey());
    }
  }

  Future<void> _onValidateAndSaveKey(
    ValidateAndSaveKey event,
    Emitter<KeySetupState> emit,
  ) async {
    AppLogger.info('ValidateAndSaveKey triggered, key length: ${event.key.length}');
    emit(const KeySetupState.validating());

    try {
      final isValid = await _keyService.validateAndSave(event.key);
      if (isValid) {
        AppLogger.info('Key validated and saved, resetting API client');
        // Recreate the global API client with the new key
        resetApiClient(event.key);
        emit(const KeySetupState.valid());
      } else {
        AppLogger.info('Key validation returned false');
        emit(const KeySetupState.invalid('API Key 无效，请检查后重试'));
      }
    } on AuthException catch (e) {
      AppLogger.error('Auth failed', error: e);
      emit(KeySetupState.invalid(e.message));
    } on NetworkException catch (e) {
      AppLogger.error('Network error', error: e);
      emit(KeySetupState.invalid(e.message));
    } on RateLimitException catch (e) {
      AppLogger.error('Rate limited', error: e);
      emit(KeySetupState.invalid(e.message));
    } on ApiException catch (e) {
      AppLogger.error('API error', error: e);
      emit(KeySetupState.invalid(e.message));
    } catch (e, st) {
      AppLogger.error('Unexpected error during validation', error: e, stackTrace: st);
      emit(KeySetupState.invalid('验证失败: $e'));
    }
  }
}
