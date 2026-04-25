import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';
import '../../shared/widgets/common_widgets.dart';

class DietScreen extends ConsumerWidget {
  const DietScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meals = ref.watch(mealEntriesProvider);
    final today = DateTime.now();
    final todayMeals = meals.where((m) =>
        m.date.year == today.year &&
        m.date.month == today.month &&
        m.date.day == today.day).toList();

    final totalCals = todayMeals.fold(0, (s, m) => s + m.calories);
    final totalProtein = todayMeals.fold(0.0, (s, m) => s + m.proteinG);
    final totalCarbs = todayMeals.fold(0.0, (s, m) => s + m.carbsG);
    final totalFat = todayMeals.fold(0.0, (s, m) => s + m.fatG);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/diet/log'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calorie summary
            AppCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Today\'s Nutrition',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(DateFormat('MMM d').format(today),
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MacroCircle(
                        value: totalCals,
                        label: 'Calories',
                        unit: 'kcal',
                        color: AppTheme.accent,
                        size: 80,
                      ),
                      _MacroBar(label: 'Protein', value: totalProtein, color: AppTheme.workoutColor, unit: 'g'),
                      _MacroBar(label: 'Carbs', value: totalCarbs, color: AppTheme.primary, unit: 'g'),
                      _MacroBar(label: 'Fat', value: totalFat, color: AppTheme.meditationColor, unit: 'g'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            SectionHeader(
              title: 'Today\'s Meals',
              actionLabel: '+ Add',
              onAction: () => context.go('/diet/log'),
            ),
            const SizedBox(height: 12),

            if (todayMeals.isEmpty)
              const EmptyState(
                emoji: '🥗',
                title: 'No meals logged',
                subtitle: 'Track what you eat to hit your nutrition goals',
              )
            else
              ...['breakfast', 'lunch', 'dinner', 'snack'].map((mealType) {
                final typeMeals = todayMeals.where((m) => m.mealType == mealType).toList();
                if (typeMeals.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        _capitalize(mealType),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: AppTheme.onSurface),
                      ),
                    ),
                    ...typeMeals.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _MealCard(
                            meal: m,
                            onDelete: () => ref
                                .read(mealEntriesProvider.notifier)
                                .delete(m.id),
                          ),
                        )),
                  ],
                );
              }),

            const SizedBox(height: 24),
            // Recent meals from past days
            if (meals.length > todayMeals.length) ...[
              const SectionHeader(title: 'Recent History'),
              const SizedBox(height: 12),
              ...meals.where((m) {
                return !(m.date.year == today.year &&
                    m.date.month == today.month &&
                    m.date.day == today.day);
              }).take(10).map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _MealCard(
                        meal: m,
                        onDelete: () =>
                            ref.read(mealEntriesProvider.notifier).delete(m.id)),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) => s[0].toUpperCase() + s.substring(1);
}

class _MacroCircle extends StatelessWidget {
  final num value;
  final String label;
  final String unit;
  final Color color;
  final double size;

  const _MacroCircle({
    required this.value,
    required this.label,
    required this.unit,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 3),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value.toStringAsFixed(0),
                  style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                Text(unit,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 10)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final String unit;

  const _MacroBar({
    required this.label,
    required this.value,
    required this.color,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '${value.toStringAsFixed(0)}$unit',
          style: TextStyle(
              color: color, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback onDelete;

  const _MealCard({required this.meal, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(meal.id),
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
            const Text('🍽️', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'P: ${meal.proteinG.toStringAsFixed(0)}g  C: ${meal.carbsG.toStringAsFixed(0)}g  F: ${meal.fatG.toStringAsFixed(0)}g',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${meal.calories}',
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
