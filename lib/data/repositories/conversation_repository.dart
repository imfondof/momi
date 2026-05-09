import 'package:drift/drift.dart';
import 'package:momi/data/database/app_database.dart';
import 'package:momi/data/database/daos/conversation_dao.dart';
import 'package:momi/domain/models/conversation.dart' as domain;

class ConversationRepository {
  ConversationRepository(this._dao);

  final ConversationDao _dao;

  Stream<List<domain.Conversation>> watchAll() {
    return _dao.watchAll().map(
          (rows) => rows.map(_toDomain).toList(),
        );
  }

  Future<domain.Conversation> getById(String id) async {
    final row = await _dao.getById(id);
    return _toDomain(row);
  }

  Future<void> create(domain.Conversation conversation) {
    return _dao.insert(ConversationsCompanion(
      id: Value(conversation.id),
      title: Value(conversation.title),
      modelId: Value(conversation.modelId),
      thinkingEnabled: Value(conversation.thinkingEnabled),
      createdAt: Value(conversation.createdAt),
      updatedAt: Value(conversation.updatedAt),
    ));
  }

  Future<void> updateTitle(String id, String title) {
    return _dao.updateTitle(id, title);
  }

  Future<void> updateTimestamp(String id) {
    return _dao.updateTimestamp(id);
  }

  Future<void> delete(String id) {
    return _dao.deleteById(id);
  }

  domain.Conversation _toDomain(Conversation row) {
    return domain.Conversation(
      id: row.id,
      title: row.title,
      modelId: row.modelId,
      thinkingEnabled: row.thinkingEnabled,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
