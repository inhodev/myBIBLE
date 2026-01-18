import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mybible/data/repositories/plan_repository.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(planRepositoryProvider).seedDefaultPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reading Plans")),
      body: FutureBuilder<List<ReadingPlan>>(
        future: ref.read(planRepositoryProvider).getAllPlans(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final plans = snapshot.data!;
          return ListView.builder(
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];
              return _PlanTile(plan: plan);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement Custom Plan Creation
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _PlanTile extends ConsumerWidget {
  final ReadingPlan plan;
  const _PlanTile({required this.plan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.read(planRepositoryProvider).getProgress(plan.id),
      builder: (context, snapshot) {
        final progress = snapshot.data;
        final isStarted = progress != null;
        final isCompleted = progress?.isCompleted ?? false;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(plan.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(isStarted 
                ? (isCompleted ? "Completed!" : "Day ${progress!.currentDay} / ${plan.totalDays}")
                : "${plan.totalDays} Days • ${plan.description}"),
            trailing: isCompleted 
                ? const Icon(Icons.check_circle, color: Colors.green)
                : ElevatedButton(
                  onPressed: () async {
                    if (!isStarted) {
                       await ref.read(planRepositoryProvider).startPlan(plan.id);
                    }
                    if (context.mounted) {
                      context.push('/plans/${plan.id}');
                    }
                  },
                  child: Text(isStarted ? "Continue" : "Start"),
                ),
            onTap: isCompleted ? () {
                // Optional: Show detail or offer restart
                context.push('/plans/${plan.id}');
            } : null,
          ),
        );
      },
    );
  }
}
