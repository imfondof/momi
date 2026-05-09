import 'package:drift/drift.dart';
import 'package:momi/data/database/app_database.dart';
import 'package:momi/data/database/tables/conversations_table.dart';

part 'conversation_dao.g.dart';

@DriftAccessor(tables: [Conversations])
class ConversationDao extends DatabaseAccessor<AppDatabase>
    with _$ConversationDaoMixin {
  ConversationDao(super.db);

  Stream<List<Conversation>> watchAll() {
    return (select(conversations)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<Conversation> getById(String id) {
    return (select(conversations)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> insert(ConversationsCompanion entry) {
    return into(conversations).insert(entry, mode: InsertMode.insertOrReplace);
  }

  Future<void> updateTitle(String id, String title) {
    return (update(conversations)..where((t) => t.id.equals(id))).write(
      ConversationsCompanion(title: Value(title)),
    );
  }

  Future<void> updateTimestamp(String id) {
    return (update(conversations)..where((t) => t.id.equals(id))).write(
      ConversationsCompanion(updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> deleteById(String id) {
    return (delete(conversations)..where((t) => t.id.equals(id))).go();
  }
}
