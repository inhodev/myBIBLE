import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mybible/data/repositories/bible_repository.dart';
import 'package:mybible/providers/settings_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:mybible/providers/reading_provider.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  final int bookId;
  final int chapterNum;

  const ReadingScreen({super.key, required this.bookId, required this.chapterNum});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  @override
  Widget build(BuildContext context) {
    final repo = ref.read(bibleRepositoryProvider);
    final settingsAsync = ref.watch(settingsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.bookId} : ${widget.chapterNum}'), 
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettingsSheet(context, ref),
          ),
        ],
      ),
      body: settingsAsync.when(
        data: (settings) {
           final readingDataAsync = ref.watch(readingDataProvider(widget.bookId, widget.chapterNum));
           final highlightsAsync = ref.watch(chapterHighlightsProvider(widget.bookId, widget.chapterNum));

           // Dynamic Font Style
           TextStyle baseStyle;
           try {
              baseStyle = GoogleFonts.getFont(settings.fontFamily, fontSize: settings.fontSize, height: 1.8);
           } catch (e) {
              baseStyle = GoogleFonts.notoSerifKr(fontSize: settings.fontSize, height: 1.8);
           }
           baseStyle = baseStyle.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color);

           return readingDataAsync.when(
             data: (data) {
                final verses = data.verses;
                final highlights = highlightsAsync.valueOrNull ?? []; // Optimistic/Safe access

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: verses.length,
                        itemBuilder: (context, index) {
                          final verse = verses[index];
                          final isHighlighted = highlights.any((h) => h.verseId == verse.id);
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: GestureDetector(
                              onTap: () {
                                ref.read(chapterHighlightsProvider(widget.bookId, widget.chapterNum).notifier)
                                   .toggleHighlight(verse.id);
                              },
                              child: Container(
                                decoration: isHighlighted 
                                   ? BoxDecoration(color: Colors.yellow.withOpacity(0.3), borderRadius: BorderRadius.circular(4)) 
                                   : null,
                                padding: const EdgeInsets.all(4), // Padding for touch area
                                child: RichText(
                                  text: TextSpan(
                                    style: baseStyle,
                                    children: [
                                      TextSpan(
                                        text: '${verse.number}  ',
                                        style: baseStyle.copyWith(
                                          fontWeight: FontWeight.bold, 
                                          fontSize: settings.fontSize * 0.7, 
                                          color: Colors.grey
                                        ),
                                      ),
                                      TextSpan(text: verse.text),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    // Navigation Bar
                    if (data.prev != null || data.next != null)
                      Container(
                        color: Theme.of(context).cardColor,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (data.prev != null)
                                TextButton.icon(
                                  onPressed: () => context.pushReplacement('/read/${data.prev!.$1}/${data.prev!.$2}'),
                                  icon: const Icon(Icons.arrow_back),
                                  label: const Text("이전 장"),
                                )
                              else
                                const SizedBox(width: 80), // Spacer
                              
                              if (data.next != null)
                                TextButton.icon(
                                  onPressed: () => context.pushReplacement('/read/${data.next!.$1}/${data.next!.$2}'),
                                  icon: const Icon(Icons.arrow_forward),
                                  label: const Text("다음 장"),
                                  iconAlignment: IconAlignment.end,
                                )
                              else
                                const SizedBox(width: 80),
                            ],
                          ),
                        ),
                      )
                  ],
                );
             },
             loading: () => const Center(child: CircularProgressIndicator()),
             error: (e, s) => Center(child: Text('Error: $e')),
           );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(settingsProvider).value!;
          return Container(
            padding: const EdgeInsets.all(20),
            height: 450, 
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("설정", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 20),
                // Font Size
                Row(
                  children: [
                    const Icon(Icons.format_size),
                    const SizedBox(width: 10),
                    const Text("글자 크기"),
                    Expanded(
                      child: Slider(
                        value: settings.fontSize,
                        min: 12,
                        max: 30,
                        divisions: 9,
                        label: settings.fontSize.round().toString(),
                        onChanged: (val) => ref.read(settingsProvider.notifier).setFontSize(val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Theme Mode
                const Text("테마", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8.0,
                  children: [
                    _ThemeChoiceChip(
                      label: "시스템", 
                      selected: settings.themeModeIndex == 0,
                      onSelected: (_) => ref.read(settingsProvider.notifier).setThemeMode(0),
                    ),
                    _ThemeChoiceChip(
                      label: "라이트", 
                      selected: settings.themeModeIndex == 1,
                      onSelected: (_) => ref.read(settingsProvider.notifier).setThemeMode(1),
                    ),
                    _ThemeChoiceChip(
                      label: "다크", 
                      selected: settings.themeModeIndex == 2,
                      onSelected: (_) => ref.read(settingsProvider.notifier).setThemeMode(2),
                    ),
                    _ThemeChoiceChip(
                      label: "세피아", 
                      selected: settings.themeModeIndex == 3,
                      onSelected: (_) => ref.read(settingsProvider.notifier).setThemeMode(3),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Font Family
                const Text("글꼴", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                   spacing: 8.0,
                   children: [
                      _ThemeChoiceChip(
                        label: "명조 (기본)",
                        selected: settings.fontFamily == 'Noto Serif KR',
                        onSelected: (_) => ref.read(settingsProvider.notifier).setFontFamily('Noto Serif KR'),
                      ),
                      _ThemeChoiceChip(
                        label: "고딕",
                        selected: settings.fontFamily == 'Noto Sans KR',
                        onSelected: (_) => ref.read(settingsProvider.notifier).setFontFamily('Noto Sans KR'),
                      ),
                       _ThemeChoiceChip(
                        label: "바탕",
                        selected: settings.fontFamily == 'Gowun Batang',
                        onSelected: (_) => ref.read(settingsProvider.notifier).setFontFamily('Gowun Batang'),
                      ),
                   ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ThemeChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _ThemeChoiceChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
    );
  }
}


