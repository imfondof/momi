import 'package:drift/drift.dart';
import 'package:momi/data/database/tables/conversations_table.dart';

class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId => text().references(Conversations, #id)();
  TextColumn get role => text()();
  TextColumn get content => text()();
  TextColumn get reasoningContent => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get promptTokens => integer().nullable()();
  IntColumn get completionTokens => integer().nullable()();
  IntColumn get reasoningTokens => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
