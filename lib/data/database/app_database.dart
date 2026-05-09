import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:momi/data/database/tables/conversations_table.dart';
import 'package:momi/data/database/tables/messages_table.dart';
import 'package:momi/data/database/daos/conversation_dao.dart';
import 'package:momi/data/database/daos/message_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Conversations, Messages], daos: [ConversationDao, MessageDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {},
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'momi', 'momi.db'));
    return NativeDatabase.createInBackground(file);
  });
}
