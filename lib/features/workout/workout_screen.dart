import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';
import '../../shared/widgets/common_widgets.dart';

class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(workoutSessionsProvider);
    final recentSessions = sessions.take(20).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Workouts')),
      body: Column(
        children: [
          // Workout type selector
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SizedBox(
              height: 100,
              child: GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                children: WorkoutType.values.take(4).map((type) {
                  return _WorkoutTypeButton(
                    type: type,
                    onTap: () => context.go('/workout/log?type=${type.name}'),
                  );
                }).toList(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: WorkoutType.values.skip(4).map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _WorkoutTypeButton(type: type,
                    onTap: () => context.go('/workout/log?type=${type.name}'),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 24),

          // History
          Expanded(
            child: recentSessions.isEmpty
                ? const EmptyState(
                    emoji: '🏋️',
                    title: 'No workouts yet',
                    subtitle: 'Tap a workout type above to log your first session',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: recentSessions.length,
                    itemBuilder: (ctx, i) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _SessionCard(
                          session: recentSessions[i],
                          onDelete: () => ref
                              .read(workoutSessionsProvider.notifier)
                              .delete(recentSessions[i].id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutTypeButton extends StatelessWidget {
  final WorkoutType type;
  final VoidCallback onTap;

  const _WorkoutTypeButton({required this.type, required this.onTap});

  Color get _color {
    switch (type) {
      case WorkoutType.weightLifting: return AppTheme.workoutColor;
      case WorkoutType.hiit: return AppTheme.accent;
      case WorkoutType.yoga: return AppTheme.meditationColor;
      case WorkoutType.meditation: return AppTheme.secondary;
      case WorkoutType.cardio: return AppTheme.primary;
      case WorkoutType.stretching: return const Color(0xFFE67E22);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(type.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            type.label,
            style: TextStyle(color: _color, fontSize: 11, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final WorkoutSession session;
  final VoidCallback onDelete;

  const _SessionCard({required this.session, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppTheme.error.withOpacity(0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.error),
      ),
      onDismissed: (_) => onDelete(),
      child: AppCard(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(session.type.emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(session.title,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${session.durationMinutes} min • ${DateFormat('MMM d').format(session.date)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (session.caloriesBurned != null)
              Column(
                children: [
                  Text(
                    '${session.caloriesBurned}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppTheme.accent),
                  ),
                  Text('kcal',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: 11)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
