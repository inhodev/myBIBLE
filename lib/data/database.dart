import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart' show rootBundle;

part 'database.g.dart';

// Tables
class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()(); // e.g., "창", "GEN"
}

class Chapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().references(Books, #id)();
  IntColumn get number => integer()();
  TextColumn get context => text().nullable()(); // Contextual Retrieval
}

class Verses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get chapterId => integer().references(Chapters, #id)();
  IntColumn get number => integer()();
  TextColumn get text => text()();
}

class ReadingPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()(); // e.g. "통독 1년"
  TextColumn get description => text()();
  IntColumn get totalDays => integer()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
}

class PlanDays extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get planId => integer().references(ReadingPlans, #id)();
  IntColumn get dayNumber => integer()();
  TextColumn get readingRange => text()(); 
  IntColumn get startBookId => integer().nullable()(); // Added for navigation
  IntColumn get startChapterId => integer().nullable()(); // Added for navigation
}

class UserPlanProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get planId => integer().references(ReadingPlans, #id)();
  IntColumn get currentDay => integer().withDefault(const Constant(1))();
  DateTimeColumn get startDate => dateTime().withDefault(currentDate)();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

class Highlights extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get verseId => integer().references(Verses, #id)();
  IntColumn get color => integer().withDefault(const Constant(0xFFFFFF00))(); // Default Yellow
  DateTimeColumn get createdAt => dateTime().withDefault(currentDate)();
}

// FTS5 Virtual Table
@DriftDatabase(tables: [Books, Chapters, Verses, ReadingPlans, PlanDays, UserPlanProgress, Highlights], include: {'fts.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4; // Bumped to 4

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
       await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
       if (from < 2) {
         await m.createTable(readingPlans);
         await m.createTable(planDays);
         await m.createTable(userPlanProgress);
       }
       if (from < 3) {
         await m.addColumn(planDays, planDays.startBookId);
         await m.addColumn(planDays, planDays.startChapterId);
       }
       if (from < 4) {
         await m.createTable(highlights);
       }
    }
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'bible.db'));

    if (!await file.exists()) {
      // Copy from assets
      try {
        final blob = await rootBundle.load('assets/bible.db');
        final buffer = blob.buffer;
        await file.writeAsBytes(buffer.asUint8List(blob.offsetInBytes, blob.lengthInBytes));
        print("Database copied from assets.");
      } catch (e) {
        print("Error copying database: $e");
        // Fallback: create empty (should not happen if asset exists)
      }
    }
    
    return NativeDatabase.createInBackground(file);
  });
}
