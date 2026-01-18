import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mybible/data/database.dart';
import 'package:mybible/data/repositories/bible_repository.dart';

part 'reading_provider.g.dart';

class ReadingPageData {
  final List<Verse> verses;
  final (int, int)? next;
  final (int, int)? prev;

  ReadingPageData({required this.verses, this.next, this.prev});
}

@riverpod
Future<ReadingPageData> readingData(ReadingDataRef ref, int bookId, int chapterNum) async {
  final repo = ref.watch(bibleRepositoryProvider);
  final chapters = await repo.getChapters(bookId);
  final chapter = chapters.firstWhere((c) => c.number == chapterNum, orElse: () => chapters.first);

  final versesFuture = repo.getVerses(chapter.id);
  final nextFuture = repo.getNextChapter(bookId, chapterNum);
  final prevFuture = repo.getPreviousChapter(bookId, chapterNum);

  final results = await Future.wait([versesFuture, nextFuture, prevFuture]);

  return ReadingPageData(
    verses: results[0] as List<Verse>,
    next: results[1] as (int, int)?,
    prev: results[2] as (int, int)?,
  );
}

@riverpod
class ChapterHighlights extends _$ChapterHighlights {
  @override
  Future<List<Highlight>> build(int bookId, int chapterNum) async {
    final repo = ref.watch(bibleRepositoryProvider);
    final chapter = await repo.getChapter(bookId, chapterNum);
    if (chapter == null) return [];
    
    return repo.getHighlights(chapter.id);
  }

  Future<void> toggleHighlight(int verseId) async {
    final repo = ref.read(bibleRepositoryProvider);
    final currentList = state.value ?? [];
    final exists = currentList.any((h) => h.verseId == verseId);

    if (exists) {
      await repo.removeHighlight(verseId);
    } else {
      await repo.saveHighlight(verseId, 0xFFFFFF00); // Yellow
    }
    // Invalidate self to refetch or optimistic update
    ref.invalidateSelf();
  }
}
