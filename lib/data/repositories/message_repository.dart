import 'package:drift/drift.dart';
import 'package:momi/data/database/app_database.dart';
import 'package:momi/data/database/daos/message_dao.dart';
import 'package:momi/domain/enums/message_role.dart';
import 'package:momi/domain/models/message.dart' as domain;

class MessageRepository {
  MessageRepository(this._dao);

  final MessageDao _dao;

  Stream<List<domain.Message>> watchByConversation(String conversationId) {
    return _dao.watchByConversation(conversationId).map(
          (rows) => rows.map(_toDomain).toList(),
        );
  }

  Future<List<domain.Message>> getByConversation(String conversationId) async {
    final rows = await _dao.getByConversation(conversationId);
    return rows.map(_toDomain).toList();
  }

  Future<void> create(domain.Message message) {
    return _dao.insert(MessagesCompanion(
      id: Value(message.id),
      conversationId: Value(message.conversationId),
      role: Value(message.role.value),
      content: Value(message.content),
      reasoningContent: Value(message.reasoningContent),
      createdAt: Value(message.createdAt),
      promptTokens: Value(message.promptTokens),
      completionTokens: Value(message.completionTokens),
      reasoningTokens: Value(message.reasoningTokens),
    ));
  }

  Future<void> delete(String id) {
    return _dao.deleteById(id);
  }

  Future<void> deleteByConversation(String conversationId) {
    return _dao.deleteByConversation(conversationId);
  }

  domain.Message _toDomain(Message row) {
    return domain.Message(
      id: row.id,
      conversationId: row.conversationId,
      role: MessageRole.fromValue(row.role),
      content: row.content,
      reasoningContent: row.reasoningContent,
      createdAt: row.createdAt,
      promptTokens: row.promptTokens,
      completionTokens: row.completionTokens,
      reasoningTokens: row.reasoningTokens,
    );
  }
}
