import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:momi/domain/enums/message_role.dart';
import 'package:momi/domain/models/message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
  });

  final Message message;
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: isUser
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: isUser ? const Radius.circular(4) : null,
            bottomLeft: !isUser ? const Radius.circular(4) : null,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reasoning content (thinking block)
            if (message.reasoningContent != null && message.reasoningContent!.isNotEmpty)
              _ThinkingBlock(content: message.reasoningContent!),

            // Main content
            _MarkdownText(
              content: message.content.isEmpty && isStreaming ? '...' : message.content,
              textStyle: Theme.of(context).textTheme.bodyLarge,
            ),

            if (isStreaming)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),

            // Copy button for non-user messages
            if (!isUser && !isStreaming && message.content.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.copy, size: 16),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: message.content));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已复制'), duration: Duration(seconds: 1)),
                    );
                  },
                  iconSize: 16,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThinkingBlock extends StatefulWidget {
  const _ThinkingBlock({required this.content});
  final String content;

  @override
  State<_ThinkingBlock> createState() => _ThinkingBlockState();
}

class _ThinkingBlockState extends State<_ThinkingBlock> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _expanded ? Icons.expand_less : Icons.expand_more,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                '思考过程',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: _MarkdownText(
              content: widget.content,
              textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const Divider(height: 8),
      ],
    );
  }
}

class _MarkdownText extends StatelessWidget {
  const _MarkdownText({
    required this.content,
    this.textStyle,
  });

  final String content;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final baseStyle = textStyle ?? Theme.of(context).textTheme.bodyLarge;
    final normalized = _normalizeMarkdown(content);

    return GptMarkdown(
      normalized,
      style: baseStyle,
      textAlign: TextAlign.start,
      imageBuilder: (context, imageUrl) {
        return Image.network(
          imageUrl,
          width: 18,
          height: 18,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox(width: 18, height: 18),
        );
      },
    );
  }

  String _normalizeMarkdown(String raw) {
    final normalizedLineBreak = raw.replaceAll('\r\n', '\n');
    final buffer = StringBuffer();

    for (final grapheme in normalizedLineBreak.characters) {
      if (_isEmojiGrapheme(grapheme)) {
        buffer.write(' ![](${_toTwemojiUrl(grapheme)}) ');
      } else {
        buffer.write(grapheme);
      }
    }

    return buffer.toString();
  }

  bool _isEmojiGrapheme(String grapheme) {
    var hasEmojiBase = false;
    for (final rune in grapheme.runes) {
      if (_isEmojiBaseRune(rune)) {
        hasEmojiBase = true;
        break;
      }
    }
    return hasEmojiBase;
  }

  bool _isEmojiBaseRune(int rune) {
    // Covers most modern emoji blocks + common symbols used as emoji.
    return (rune >= 0x1F000 && rune <= 0x1FAFF) ||
        (rune >= 0x2600 && rune <= 0x27BF) ||
        (rune >= 0x1F1E6 && rune <= 0x1F1FF) ||
        rune == 0x00A9 || // ©
        rune == 0x00AE || // ®
        rune == 0x2122 || // ™
        rune == 0x3030 || // 〰
        rune == 0x303D || // 〽
        rune == 0x3297 || // ㊗
        rune == 0x3299; // ㊙
  }

  String _toTwemojiUrl(String grapheme) {
    final codepoints = grapheme.runes
        // Twemoji filename convention drops variation selector-16.
        .where((r) => r != 0xFE0F)
        .map((r) => r.toRadixString(16))
        .join('-');
    return 'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72/$codepoints.png';
  }
}
