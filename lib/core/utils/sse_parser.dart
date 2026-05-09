import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

/// Transforms a raw byte stream (from Dio's ResponseType.stream) into
/// parsed JSON objects from SSE `data:` lines.
///
/// Handles TCP fragmentation by buffering partial lines.
/// Strips the `data: ` prefix, skips empty lines and `[DONE]`.
class SseParser extends StreamTransformerBase<Uint8List, Map<String, dynamic>> {
  SseParser();

  @override
  Stream<Map<String, dynamic>> bind(Stream<Uint8List> stream) {
    return Stream.multi((controller) {
      final buffer = StringBuffer();

      stream.listen(
        (chunk) {
          buffer.write(utf8.decode(chunk, allowMalformed: true));
          final raw = buffer.toString();
          final lines = raw.split('\n');

          // Keep the last potentially-incomplete line in the buffer
          buffer.clear();
          buffer.write(lines.last);

          for (var i = 0; i < lines.length - 1; i++) {
            final line = lines[i].trim();
            if (line.isEmpty) continue;
            if (!line.startsWith('data:')) continue;

            final data = line.substring(5).trim();
            if (data == '[DONE]') {
              controller.close();
              return;
            }

            try {
              controller.add(jsonDecode(data) as Map<String, dynamic>);
            } on FormatException {
              // Malformed JSON from API, skip
            }
          }
        },
        onError: controller.addError,
        onDone: () {
          // Process any remaining data in the buffer
          final remaining = buffer.toString().trim();
          if (remaining.isNotEmpty &&
              remaining.startsWith('data:') &&
              remaining != 'data: [DONE]') {
            final data = remaining.substring(5).trim();
            try {
              controller.add(jsonDecode(data) as Map<String, dynamic>);
            } on FormatException {
              // ignore
            }
          }
          controller.close();
        },
        cancelOnError: true,
      );
    });
  }
}
