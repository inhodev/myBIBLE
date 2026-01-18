import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mybible/data/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'plan_repository.g.dart';

@Riverpod(keepAlive: true)
PlanRepository planRepository(Ref ref) {
  return PlanRepository(ref.watch(databaseProvider));
}

class PlanRepository {
  final AppDatabase _db;

  PlanRepository(this._db);

  Future<List<ReadingPlan>> getAllPlans() {
    return _db.select(_db.readingPlans).get();
  }

  /// Returns plans that the user has started and NOT completed
  Future<List<ReadingPlan>> getActivePlans() async {
    final query = _db.select(_db.readingPlans).join([
      innerJoin(
        _db.userPlanProgress,
        _db.userPlanProgress.planId.equalsExp(_db.readingPlans.id),
      )
    ])..where(_db.userPlanProgress.isCompleted.equals(false)); // Filter out completed
    
    final result = await query.get();
    return result.map((row) => row.readTable(_db.readingPlans)).toList();
  }

  /// Starts a plan by creating a progress entry
  Future<void> startPlan(int planId) async {
    // Check if already active
    final existing = await (_db.select(_db.userPlanProgress)
      ..where((t) => t.planId.equals(planId))
    ).getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.userPlanProgress).insert(UserPlanProgressCompanion(
        planId: Value(planId),
        currentDay: const Value(1),
        startDate: Value(DateTime.now()),
        isCompleted: const Value(false),
      ));
    }
  }

  /// Gets the user's progress for a specific plan
  Future<UserPlanProgressData?> getProgress(int planId) {
    return (_db.select(_db.userPlanProgress)
      ..where((t) => t.planId.equals(planId))
    ).getSingleOrNull();
  }

  /// Gets the reading assignment for a specific day of a plan
  Future<PlanDay?> getPlanDay(int planId, int dayNumber) {
    return (_db.select(_db.planDays)
      ..where((t) => t.planId.equals(planId) & t.dayNumber.equals(dayNumber))
    ).getSingleOrNull();
  }
  
  /// Marks the current day as complete and advances to next day
  Future<void> completeDay(int planId) async {
    final progress = await getProgress(planId);
    if (progress == null) return;
    
    final plan = await (_db.select(_db.readingPlans)..where((t) => t.id.equals(planId))).getSingle();
    
    if (progress.currentDay < plan.totalDays) {
      await (_db.update(_db.userPlanProgress)..where((t) => t.id.equals(progress.id))).write(
        UserPlanProgressCompanion(
          currentDay: Value(progress.currentDay + 1),
        ),
      );
    } else {
      // Completed the plan!
       await (_db.update(_db.userPlanProgress)..where((t) => t.id.equals(progress.id))).write(
        const UserPlanProgressCompanion(
          isCompleted: Value(true),
        ),
      );
    }
  }

  Future<int> createPlan(String title, int totalDays) {
    return _db.into(_db.readingPlans).insert(ReadingPlansCompanion(
      title: Value(title),
      description: const Value('Custom Plan'),
      totalDays: Value(totalDays),
      isCustom: const Value(true),
    ));
  }

  // Seeding default plans
  Future<void> seedDefaultPlans() async {
    final count = await _db.select(_db.readingPlans).get();
    if (count.isNotEmpty) return;

    // 1. One Year Chronological (Simple generation)
    final planId = await _db.into(_db.readingPlans).insert(ReadingPlansCompanion(
       title: const Value("통독 1년 (Chronological)"),
       description: const Value("1년 동안 성경 전체를 읽는 계획"),
       totalDays: const Value(365),
       isCustom: const Value(false)
    ));
    
    // Fetch all chapters to generate the schedule
    // Query: Select all chapters ordered by BookId, Number
    // Note: This logic assumes 'id' in Chapters is roughly sequential or we should join Books.
    // Let's join to be safe.
    final allChapters = await (_db.select(_db.chapters)
        ..orderBy([(t) => OrderingTerm(expression: t.bookId), (t) => OrderingTerm(expression: t.number)])
      ).get();

    if (allChapters.isEmpty) {
        print("Warning: No chapters found. Cannot seed PlanDays.");
        return; 
    }

    // 1189 chapters / 365 days ~= 3.25
    int totalChapters = allChapters.length;
    int chaptersPerDay = (totalChapters / 365).ceil(); // ~4
    // Better: Floating point accumulator
    
    // Simple distribution
    int currentChapterIdx = 0;
    
    for (int day = 1; day <= 365; day++) {
        if (currentChapterIdx >= totalChapters) break;
        
        int endIdx = currentChapterIdx + 3; // Take 3 per day
        if (day % 3 == 0) endIdx++; // Take 4 every 3rd day roughly to catch up
        
        // Adjust for bounds
        if (endIdx > totalChapters) endIdx = totalChapters;
        
        // Get range string
        // Start: BookName ChapterNum
        // End: BookName ChapterNum
        // We need Book names. This is getting complex for a seed function inside a transaction usually.
        // For now, let's just store the IDs or a simplified string.
        
        // Actually, fetching book names for 1189 chapters here might be slow if individual queries.
        // But we already have allChapters. NOTE: allChapters from clean select doesn't have book name unless we joined or cached.
        
        // Let's just create a generic "Reading Range" string using IDs for now, or just trust the user will click "Go".
        // Better: Fetch books once.
        final books = await _db.select(_db.books).get();
        final bookMap = {for (var b in books) b.id: b.name};

        final startChap = allChapters[currentChapterIdx];
        final endChap = allChapters[endIdx - 1];
        
        String rangeText;
        if (startChap.bookId == endChap.bookId) {
             rangeText = "${bookMap[startChap.bookId]} ${startChap.number}-${endChap.number}";
        } else {
             rangeText = "${bookMap[startChap.bookId]} ${startChap.number} - ${bookMap[endChap.bookId]} ${endChap.number}";
        }

        await _db.into(_db.planDays).insert(PlanDaysCompanion(
            planId: Value(planId),
            dayNumber: Value(day),
            readingRange: Value(rangeText),
            startBookId: Value(startChap.bookId),
            startChapterId: Value(startChap.number),
        ));
        
        currentChapterIdx = endIdx;
    }
  }
}
