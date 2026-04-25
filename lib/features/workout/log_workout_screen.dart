import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';

class LogWorkoutScreen extends ConsumerStatefulWidget {
  final String workoutType;

  const LogWorkoutScreen({super.key, required this.workoutType});

  @override
  ConsumerState<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends ConsumerState<LogWorkoutScreen> {
  late WorkoutType _type;
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  int _duration = 30;
  int? _calories;
  final List<WorkoutExercise> _exercises = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _type = WorkoutType.values.firstWhere(
      (t) => t.name == widget.workoutType,
      orElse: () => WorkoutType.weightLifting,
    );
    _titleController.text = '${_type.label} Session';
    _addDefaultExercises();
  }

  void _addDefaultExercises() {
    final defaults = _getDefaultExercises(_type);
    _exercises.addAll(defaults);
  }

  List<WorkoutExercise> _getDefaultExercises(WorkoutType type) {
    switch (type) {
      case WorkoutType.weightLifting:
        return [
          WorkoutExercise(name: 'Bench Press', sets: 3, reps: 10),
          WorkoutExercise(name: 'Squat', sets: 3, reps: 10),
          WorkoutExercise(name: 'Deadlift', sets: 3, reps: 8),
        ];
      case WorkoutType.hiit:
        return [
          WorkoutExercise(name: 'Burpees', sets: 4, durationSeconds: 30),
          WorkoutExercise(name: 'Jump Squats', sets: 4, durationSeconds: 30),
          WorkoutExercise(name: 'Mountain Climbers', sets: 4, durationSeconds: 30),
        ];
      case WorkoutType.yoga:
        return [
          WorkoutExercise(name: 'Sun Salutation', sets: 3, durationSeconds: 120),
          WorkoutExercise(name: 'Warrior Pose', sets: 2, durationSeconds: 60),
          WorkoutExercise(name: 'Child\'s Pose', durationSeconds: 120),
        ];
      case WorkoutType.meditation:
        return [
          WorkoutExercise(name: 'Breathing Exercise', durationSeconds: 300),
          WorkoutExercise(name: 'Body Scan', durationSeconds: 600),
        ];
      case WorkoutType.cardio:
        return [WorkoutExercise(name: 'Running', durationSeconds: 1800)];
      case WorkoutType.stretching:
        return [WorkoutExercise(name: 'Full Body Stretch', durationSeconds: 600)];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);

    final session = WorkoutSession(
      id: const Uuid().v4(),
      type: _type,
      title: _titleController.text.trim(),
      date: DateTime.now(),
      durationMinutes: _duration,
      exercises: _exercises,
      caloriesBurned: _calories,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      completed: true,
    );

    await ref.read(workoutSessionsProvider.notifier).save(session);
    if (mounted) {
      context.go('/workout');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout logged! Great job! 💪')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_type.emoji} Log ${_type.label}'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: const Text('Save',
                style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            TextField(
              controller: _titleController,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: const InputDecoration(
                hintText: 'Session title',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 16),

            // Duration & Calories Row
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Duration',
                    value: '$_duration min',
                    icon: Icons.timer_outlined,
                    onEdit: () => _editDuration(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    label: 'Calories',
                    value: _calories != null ? '$_calories kcal' : 'Tap to add',
                    icon: Icons.local_fire_department_outlined,
                    onEdit: () => _editCalories(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Exercises
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Exercises', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: () => _addExercise(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._exercises.asMap().entries.map((e) {
              return _ExerciseTile(
                exercise: e.value,
                index: e.key,
                onToggle: () => setState(() {
                  _exercises[e.key].completed = !_exercises[e.key].completed;
                }),
                onDelete: () => setState(() => _exercises.removeAt(e.key)),
              );
            }),

            const SizedBox(height: 20),
            // Notes
            Text('Notes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'How did it go? Any observations...',
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Save Workout'),
            ),
          ],
        ),
      ),
    );
  }

  void _editDuration(BuildContext context) async {
    final ctrl = TextEditingController(text: _duration.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Duration (minutes)'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: 'min'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text);
              if (v != null && v > 0) Navigator.pop(ctx, v);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (result != null) setState(() => _duration = result);
  }

  void _editCalories(BuildContext context) async {
    final ctrl = TextEditingController(text: _calories?.toString() ?? '');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Calories Burned'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: 'kcal'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text);
              if (v != null && v > 0) Navigator.pop(ctx, v);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (result != null) setState(() => _calories = result);
  }

  void _addExercise(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final setsCtrl = TextEditingController();
    final repsCtrl = TextEditingController();
    final durCtrl = TextEditingController();

    final result = await showDialog<WorkoutExercise>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Add Exercise'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Exercise name')),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: TextField(
                      controller: setsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'Sets'))),
              const SizedBox(width: 8),
              Expanded(
                  child: TextField(
                      controller: repsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'Reps'))),
            ]),
            const SizedBox(height: 8),
            TextField(
                controller: durCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    hintText: 'Duration (secs)', suffixText: 's')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(
                  ctx,
                  WorkoutExercise(
                    name: nameCtrl.text.trim(),
                    sets: int.tryParse(setsCtrl.text),
                    reps: int.tryParse(repsCtrl.text),
                    durationSeconds: int.tryParse(durCtrl.text),
                  ));
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null) setState(() => _exercises.add(result));
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onEdit;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primary, size: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodyMedium),
                Text(value,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppTheme.primary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final WorkoutExercise exercise;
  final int index;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ExerciseTile({
    required this.exercise,
    required this.index,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: exercise.completed
              ? AppTheme.primary.withOpacity(0.08)
              : AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: exercise.completed
                ? AppTheme.primary.withOpacity(0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: Icon(
                exercise.completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: exercise.completed ? AppTheme.primary : AppTheme.onSurface,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            decoration: exercise.completed
                                ? TextDecoration.lineThrough
                                : null,
                          )),
                  if (exercise.sets != null || exercise.durationSeconds != null)
                    Text(
                      _getSubtitle(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16, color: AppTheme.onSurface),
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            ),
          ],
        ),
      ),
    );
  }

  String _getSubtitle() {
    if (exercise.sets != null && exercise.reps != null) {
      return '${exercise.sets} sets × ${exercise.reps} reps';
    } else if (exercise.sets != null && exercise.durationSeconds != null) {
      return '${exercise.sets} sets × ${exercise.durationSeconds}s';
    } else if (exercise.durationSeconds != null) {
      final m = exercise.durationSeconds! ~/ 60;
      final s = exercise.durationSeconds! % 60;
      return m > 0 ? '${m}m ${s}s' : '${s}s';
    }
    return '';
  }
}
