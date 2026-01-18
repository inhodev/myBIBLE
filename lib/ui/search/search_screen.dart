import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mybible/data/repositories/bible_repository.dart';
import 'package:mybible/domain/search_result.dart';
import 'dart:async';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<VerseSearchResult>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  
  final repo = ref.read(bibleRepositoryProvider);
  return repo.search(query);
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchQueryProvider.notifier).state = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search (Contextual)',
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
      ),
      body: resultsAsync.when(
        data: (results) {
          if (results.isEmpty && ref.read(searchQueryProvider).isNotEmpty) {
            return const Center(child: Text("No results found."));
          }
          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final item = results[index];
              return ListTile(
                title: Text('${item.bookName} ${item.chapterNumber}:${item.verseNumber}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.text, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (item.context != null)
                      Text(
                        "Ctx: ${item.context}", 
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                        maxLines: 1, 
                        overflow: TextOverflow.ellipsis
                      ),
                  ],
                ),
                onTap: () {
                  context.push('/read/${item.bookId}/${item.chapterNumber}');
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
