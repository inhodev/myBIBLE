import 'package:mybible/data/repositories/plan_repository.dart';
import 'package:mybible/data/database.dart'; // For UserPlanProgressData if needed

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bible')),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: DailyReadingWidget(),
          ),
          const SliverToBoxAdapter(
             child: Padding(
               padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
               child: Text("성경 목록", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
             ),
          ),
          FutureBuilder(
            future: ref.read(bibleRepositoryProvider).getBooks(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
              
              final books = snapshot.data as List<dynamic>; // List<Book>
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final book = books[index];
                    return ListTile(
                      title: Text(book.name),
                      onTap: () => context.go('/read/${book.id}/1'),
                    );
                  },
                  childCount: books.length,
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: "plans",
            onPressed: () => context.push('/plans'),
            child: const Icon(Icons.calendar_today),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "search",
            onPressed: () => context.push('/search'),
            child: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }
}

class DailyReadingWidget extends ConsumerWidget {
  const DailyReadingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(planRepositoryProvider).getActivePlans(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final activePlans = snapshot.data!;
        
        if (activePlans.isEmpty) {
          return Card(
            margin: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              title: const Text("매일 성경 읽기를 시작해보세요!"),
              subtitle: const Text("다양한 읽기표가 준비되어 있습니다."),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => context.push('/plans'),
            ),
          );
        }

        final plan = activePlans.first; // Just show first active plan for now
        return FutureBuilder(
           future: ref.read(planRepositoryProvider).getProgress(plan.id),
           builder: (context, progressSnap) {
             if (!progressSnap.hasData) return const SizedBox.shrink();
             final progress = progressSnap.data!;
             
             return FutureBuilder(
               future: ref.read(planRepositoryProvider).getPlanDay(plan.id, progress.currentDay),
               builder: (context, daySnap) {
                 if (!daySnap.hasData) return const SizedBox.shrink();
                 final day = daySnap.data!;
                 
                 return Card(
                   margin: const EdgeInsets.all(16),
                   elevation: 4,
                   child: Padding(
                     padding: const EdgeInsets.all(16.0),
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text("오늘의 말씀", style: Theme.of(context).textTheme.labelLarge),
                             Text(plan.title, style: Theme.of(context).textTheme.bodySmall),
                           ],
                         ),
                         const SizedBox(height: 10),
                         Text(day.readingRange, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                         const SizedBox(height: 10),
                         
                         // Context Summary
                         if (day.startBookId != null && day.startChapterId != null)
                           FutureBuilder(
                             future: ref.read(bibleRepositoryProvider).getChapter(day.startBookId!, day.startChapterId!),
                             builder: (context, chapterSnap) {
                               if (chapterSnap.hasData && chapterSnap.data?.context != null) {
                                 return Container(
                                   margin: const EdgeInsets.symmetric(vertical: 12.0),
                                   padding: const EdgeInsets.all(12),
                                   decoration: BoxDecoration(
                                     color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                                     borderRadius: BorderRadius.circular(8),
                                     border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.2)),
                                   ),
                                   child: Row(
                                     crossAxisAlignment: CrossAxisAlignment.start,
                                     children: [
                                       Icon(Icons.lightbulb_outline, size: 16, color: Theme.of(context).colorScheme.primary),
                                       const SizedBox(width: 8),
                                       Expanded(
                                         child: Text(
                                           chapterSnap.data!.context!,
                                           style: Theme.of(context).textTheme.bodySmall,
                                           maxLines: 2,
                                           overflow: TextOverflow.ellipsis,
                                         ),
                                       ),
                                     ],
                                   ),
                                 );
                               }
                               return const SizedBox.shrink();
                             },
                           ),

                         const SizedBox(height: 8),
                         Row(
                           children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: progress.currentDay / plan.totalDays,
                                    minHeight: 6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text("${(progress.currentDay / plan.totalDays * 100).toInt()}%", style: Theme.of(context).textTheme.labelSmall),
                           ],
                         ),
                         const SizedBox(height: 16),
                         Row(
                           mainAxisAlignment: MainAxisAlignment.end,
                           children: [
                             TextButton(
                               onPressed: () => context.push('/plans/${plan.id}'), // Go to detail
                               child: const Text("진도표 보기"),
                             ),
                             const SizedBox(width: 8),
                             if (day.startBookId != null && day.startChapterId != null)
                               FilledButton.icon(
                                 onPressed: () => context.push('/read/${day.startBookId}/${day.startChapterId}'),
                                 icon: const Icon(Icons.menu_book),
                                 label: const Text("지금 읽기"),
                               ),
                           ],
                         )
                       ],
                     ),
                   ),
                 );
               }
             );
           }
        );
      },
    );
  }
}
