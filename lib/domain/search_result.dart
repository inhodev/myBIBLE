class VerseSearchResult {
  final int verseId;
  final int bookId; // Added
  final String bookName;
  final int chapterNumber;
  final int verseNumber;
  final String text;
  final String? context;
  final double score;

  VerseSearchResult({
    required this.verseId,
    required this.bookId,
    required this.bookName,
    required this.chapterNumber,
    required this.verseNumber,
    required this.text,
    this.context,
    this.score = 0.0,
  });
}
