import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mybible/data/repositories/plan_repository.dart';
import 'package:mybible/data/database.dart'; // For PlanDay entity access if needed

class PlanDetailScreen extends ConsumerStatefulWidget {
  final int planId;

  const PlanDetailScreen({super.key, required this.planId});

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch the progress for this plan
    // We need a way to watch the specific plan's progress. 
    // PlanRepository currently returns Future, so we might need a Stream or just FutureBuilder that we refresh.
    // For better UX, we should probably add a textual Stream provider or just use FutureBuilder and refresh on state changes.
    
    // Let's rely on FutureBuilder for now, and setState to refresh.
    
    return Scaffold(
      appBar: AppBar(title: const Text("Plan Details")),
      body: FutureBuilder<UserPlanProgressData?>(
        future: ref.read(planRepositoryProvider).getProgress(widget.planId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
             return const Center(child: CircularProgressIndicator());
          }
          
          final progress = snapshot.data;
          // If no progress, it means not started (though we likely started it before navigating here).
          // But technically handling null is good.
          
          if (progress == null) {
            return Center(
              child: ElevatedButton(
                onPressed: () async {
                   await ref.read(planRepositoryProvider).startPlan(widget.planId);
                   setState(() {});
                },
                child: const Text("Start Plan"),
              ),
            );
          }
          
          return _buildPlanView(context, progress);
        },
      ),
    );
  }

  Widget _buildPlanView(BuildContext context, UserPlanProgressData progress) {
    return FutureBuilder<List<ReadingPlan>>(
       future: ref.read(planRepositoryProvider).getAllPlans(), // Inefficient but simple for now
       builder: (context, snap) {
         if (!snap.hasData) return const SizedBox();
         final plan = snap.data!.firstWhere((p) => p.id == widget.planId);
         
         final isCompleted = progress.isCompleted;

         return Column(
           children: [
             Padding(
               padding: const EdgeInsets.all(16.0),
               child: Column(
                 children: [
                   Text(plan.title, style: Theme.of(context).textTheme.headlineSmall),
                   const SizedBox(height: 10),
                   if (isCompleted)
                     const Chip(
                       label: Text("Reading Plan Completed!"), 
                       avatar: Icon(Icons.check_circle, color: Colors.green),
                       backgroundColor: Colors.greenAccent,
                      )
                   else
                     Column(
                        children: [
                           LinearProgressIndicator(value: progress.currentDay / plan.totalDays),
                           const SizedBox(height: 5),
                           Text("Day ${progress.currentDay} of ${plan.totalDays}"),
                        ]
                     )
                 ],
               ),
             ),
             Expanded(
               child: FutureBuilder<PlanDay?>(
                 future: ref.read(planRepositoryProvider).getPlanDay(widget.planId, progress.currentDay),
                 builder: (context, daySnap) {
                   if (daySnap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                   }
                   
                   // If completed, maybe show a summary or just the last day?
                   // If isCompleted is true, currentDay is likely the last day.
                   
                   if (!daySnap.hasData || daySnap.data == null) {
                     return const Center(child: Text("No readings for today."));
                   }
                   
                   final day = daySnap.data!;
                   return Center(
                     child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         if (!isCompleted) ...[
                            Text("Today's Reading", style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                         ],
                         Text(day.readingRange, style: Theme.of(context).textTheme.headlineMedium),
                         const SizedBox(height: 30),
                         if (day.startBookId != null && day.startChapterId != null)
                           ElevatedButton.icon(
                             onPressed: () {
                               context.push('/read/${day.startBookId}/${day.startChapterId}');
                             },
                             icon: const Icon(Icons.menu_book),
                             label: Text(isCompleted ? "Review Reading" : "Read Now"),
                           ),
                         const SizedBox(height: 20),
                         checkButton(progress),
                       ],
                     ),
                   );
                 },
               ),
             ),
           ],
         );
       }
    );
  }
  
  Widget checkButton(UserPlanProgressData progress) {
    if (progress.isCompleted) {
      return const SizedBox.shrink(); // Hide button if completed
    }
    return ElevatedButton(
      onPressed: () async {
        await ref.read(planRepositoryProvider).completeDay(widget.planId);
        setState(() {}); // Refresh logic
      },
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white, backgroundColor: Theme.of(context).primaryColor,
      ),
      child: const Text("Mark Day Complete"),
    );
  }
}
