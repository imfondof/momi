import 'dart:async';

import 'package:dio/dio.dart';
import 'package:momi/core/constants/api_constants.dart';
import 'package:momi/core/errors/app_exception.dart';
import 'package:momi/core/utils/logger.dart';
import 'package:momi/core/utils/sse_parser.dart';
import 'package:momi/data/api/dto/chat_completion_request.dart';
import 'package:momi/data/api/dto/chat_completion_response.dart';
import 'package:momi/data/api/dto/stream_chunk.dart';
import 'package:momi/data/api/dto/tts_request.dart';
import 'package:momi/data/api/mimo_api_client.dart';

class OpenAiMimoClient implements MimoApiClient {
  OpenAiMimoClient({required String apiKey, Dio? dio})
      : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: ApiConstants.openAiBaseUrl,
      headers: {
        ApiConstants.openAiKeyHeader: 'Bearer $apiKey',
        ApiConstants.contentTypeHeader: ApiConstants.jsonContentType,
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
    );
  }

  final Dio _dio;

  Map<String, dynamic> _buildRequestBody(ChatCompletionRequest request) {
    final body = <String, dynamic>{
      'model': request.model,
      'messages': request.messages.map((m) {
        final msg = <String, dynamic>{
          'role': m.role,
          'content': m.content,
        };
        if (m.reasoningContent != null) {
          msg['reasoning_content'] = m.reasoningContent;
        }
        return msg;
      }).toList(),
      'stream': request.stream,
      'thinking': {
        'type': request.thinkingEnabled ? 'enabled' : 'disabled',
      },
    };

    if (request.temperature != null) {
      body['temperature'] = request.temperature;
    }
    if (request.maxTokens != null) {
      body['max_completion_tokens'] = request.maxTokens;
    }
    if (request.audio != null) {
      body['audio'] = {
        'format': request.audio!.format,
        if (request.audio!.voice != null) 'voice': request.audio!.voice,
      };
    }

    return body;
  }

  @override
  Stream<StreamChunk> chatCompletionStream(ChatCompletionRequest request) {
    final controller = StreamController<StreamChunk>();

    () async {
      CancelToken? cancelToken;
      cancelToken = CancelToken();

      try {
        AppLogger.info('SSE request: model=${request.model}, thinking=${request.thinkingEnabled}');

        final response = await _dio.post<ResponseBody>(
          ApiConstants.chatCompletionsPath,
          data: _buildRequestBody(request),
          options: Options(responseType: ResponseType.stream),
          cancelToken: cancelToken,
        );

        final stream = response.data!.stream;
        final sseStream = SseParser().bind(stream);

        await for (final json in sseStream) {
          final choices = json['choices'] as List?;
          if (choices == null || choices.isEmpty) continue;

          final choice = choices[0] as Map<String, dynamic>;
          final delta = choice['delta'] as Map<String, dynamic>?;
          final finishReason = choice['finish_reason'] as String?;

          if (delta != null) {
            controller.add(StreamChunk(
              content: delta['content'] as String?,
              reasoningContent: delta['reasoning_content'] as String?,
              finishReason: finishReason,
              audioData: (delta['audio'] as Map<String, dynamic>?)?['data'] as String?,
            ));
          }

          if (finishReason != null) {
            final usage = json['usage'] as Map<String, dynamic>?;
            if (usage != null) {
              controller.add(StreamChunk(
                finishReason: finishReason,
                usage: ChunkUsage(
                  promptTokens: usage['prompt_tokens'] as int? ?? 0,
                  completionTokens: usage['completion_tokens'] as int? ?? 0,
                  reasoningTokens: (usage['completion_tokens_details']
                      as Map<String, dynamic>?)?['reasoning_tokens'] as int?,
                ),
              ));
            }
          }
        }

        await controller.close();
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) {
          AppLogger.info('SSE request cancelled');
          await controller.close();
          return;
        }
        final error = _mapDioError(e);
        AppLogger.error('SSE request failed', error: error);
        controller.addError(error);
        await controller.close();
      } catch (e, st) {
        AppLogger.error('SSE stream error', error: e, stackTrace: st);
        controller.addError(ApiException(e.toString()));
        await controller.close();
      }
    }();

    return controller.stream;
  }

  @override
  Future<ChatCompletionResponse> chatCompletion(ChatCompletionRequest request) async {
    try {
      final body = _buildRequestBody(request);
      body['stream'] = false;

      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.chatCompletionsPath,
        data: body,
      );

      final data = response.data!;
      final choices = data['choices'] as List;
      final message = choices[0]['message'] as Map<String, dynamic>;
      final usage = data['usage'] as Map<String, dynamic>?;

      return ChatCompletionResponse(
        content: message['content'] as String? ?? '',
        reasoningContent: message['reasoning_content'] as String?,
        finishReason: choices[0]['finish_reason'] as String?,
        audioData: (message['audio'] as Map<String, dynamic>?)?['data'] as String?,
        usage: usage != null
            ? ResponseUsage(
                promptTokens: usage['prompt_tokens'] as int? ?? 0,
                completionTokens: usage['completion_tokens'] as int? ?? 0,
                reasoningTokens: (usage['completion_tokens_details']
                    as Map<String, dynamic>?)?['reasoning_tokens'] as int?,
              )
            : null,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<String> textToSpeech(TtsRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.chatCompletionsPath,
        data: {
          'model': 'mimo-v2.5-tts',
          'messages': [
            {'role': 'user', 'content': '请朗读以下文本'},
            {'role': 'assistant', 'content': request.text},
          ],
          'audio': {
            'format': request.format,
            'voice': request.voice,
          },
        },
      );

      final data = response.data!;
      final choices = data['choices'] as List;
      final message = choices[0]['message'] as Map<String, dynamic>;
      final audio = message['audio'] as Map<String, dynamic>;

      return audio['data'] as String;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<bool> validateKey(String apiKey) async {
    AppLogger.info('Validating API key: ${apiKey.substring(0, 8)}...');

    final testDio = Dio(BaseOptions(
      baseUrl: ApiConstants.openAiBaseUrl,
      headers: {
        ApiConstants.openAiKeyHeader: 'Bearer $apiKey',
        ApiConstants.contentTypeHeader: ApiConstants.jsonContentType,
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));

    try {
      final response = await testDio.post<Map<String, dynamic>>(
        ApiConstants.chatCompletionsPath,
        data: {
          'model': 'mimo-v2-flash',
          'messages': [
            {'role': 'user', 'content': 'hi'}
          ],
          'max_completion_tokens': 1,
        },
      );

      final statusCode = response.statusCode;
      AppLogger.info('Validation response: statusCode=$statusCode');

      if (statusCode != null && statusCode >= 200 && statusCode < 300) {
        AppLogger.info('API key validated successfully');
        return true;
      }

      AppLogger.error('Validation failed: unexpected status $statusCode');
      return false;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final responseBody = e.response?.data;
      AppLogger.error(
        'Validation DioException: type=${e.type}, statusCode=$statusCode, body=$responseBody',
        error: e,
      );

      if (statusCode == 401 || statusCode == 403) {
        throw AuthException('API Key 无效或已过期，请检查后重试');
      }
      if (statusCode == 429) {
        throw RateLimitException('请求过于频繁，请稍后重试');
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw const NetworkException('连接超时，请检查网络');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        throw const NetworkException('响应超时，请检查网络');
      }
      if (e.type == DioExceptionType.connectionError) {
        throw const NetworkException('无法连接到服务器，请检查网络');
      }

      final msg = responseBody?['error']?['message'] as String? ?? e.message ?? '未知错误';
      throw ApiException('验证失败: $msg', statusCode: statusCode);
    } catch (e) {
      if (e is AppException) rethrow;
      AppLogger.error('Validation unexpected error', error: e);
      throw ApiException('验证失败: $e');
    }
  }

  AppException _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('网络连接超时');
      case DioExceptionType.connectionError:
        return const NetworkException('无法连接到服务器');
      case DioExceptionType.cancel:
        return const ApiException('请求已取消');
      default:
        final statusCode = e.response?.statusCode;
        // Response data may be ResponseBody (stream) for SSE requests, not a Map
        final data = e.response?.data;
        String message;
        if (data is Map<String, dynamic>) {
          message = data['error']?['message'] as String? ??
              data['message'] as String? ??
              e.message ??
              '未知错误';
        } else {
          message = e.message ?? '未知错误';
        }

        if (statusCode == 401 || statusCode == 403) {
          return AuthException(message);
        }
        if (statusCode == 429) {
          return RateLimitException(message);
        }
        return ApiException(message, statusCode: statusCode);
    }
  }
}
