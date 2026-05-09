import 'package:drift/drift.dart';
import 'package:momi/data/database/app_database.dart';
import 'package:momi/data/database/tables/messages_table.dart';

part 'message_dao.g.dart';

@DriftAccessor(tables: [Messages])
class MessageDao extends DatabaseAccessor<AppDatabase>
    with _$MessageDaoMixin {
  MessageDao(super.db);

  Stream<List<Message>> watchByConversation(String conversationId) {
    return (select(messages)
          ..where((t) => t.conversationId.equals(conversationId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<List<Message>> getByConversation(String conversationId) {
    return (select(messages)
          ..where((t) => t.conversationId.equals(conversationId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<void> insert(MessagesCompanion entry) {
    return into(messages).insert(entry, mode: InsertMode.insertOrReplace);
  }

  Future<void> deleteByConversation(String conversationId) {
    return (delete(messages)
          ..where((t) => t.conversationId.equals(conversationId)))
        .go();
  }

  Future<void> deleteById(String id) {
    return (delete(messages)..where((t) => t.id.equals(id))).go();
  }
}
