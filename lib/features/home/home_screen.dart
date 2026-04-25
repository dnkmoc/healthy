import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';
import '../../shared/widgets/common_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final todayWorkouts = ref.watch(todayWorkoutsProvider);
    final todayCalories = ref.watch(todayCaloriesProvider);
    final weeklyWorkouts = ref.watch(weeklyWorkoutCountProvider);
    final plans = ref.watch(healthPlansProvider);
    final activePlan = plans.where((p) => p.isActive).firstOrNull;

    final greeting = _getGreeting();
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(today,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppTheme.onSurface)),
                          const SizedBox(height: 4),
                          Text('$greeting, ${profile?.name ?? 'there'}! 👋',
                              style: Theme.of(context).textTheme.headlineLarge),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => context.go('/profile'),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              profile?.name.isNotEmpty == true
                                  ? profile!.name[0].toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Today\'s Calories',
                          value: todayCalories.toString(),
                          unit: 'kcal',
                          icon: Icons.local_fire_department,
                          color: AppTheme.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'This Week',
                          value: weeklyWorkouts.toString(),
                          unit: 'workouts',
                          icon: Icons.fitness_center,
                          color: AppTheme.workoutColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // AI Coach CTA
                  AppCard(
                    color: AppTheme.primary.withOpacity(0.1),
                    onTap: () => context.go('/chat'),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('🤖', style: TextStyle(fontSize: 24)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Chat with Coach Aria',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: AppTheme.primary)),
                              const SizedBox(height: 2),
                              Text(
                                activePlan != null
                                    ? 'Active plan: ${activePlan.title}'
                                    : 'Get a personalized plan',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: AppTheme.onSurface),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios,
                            size: 14, color: AppTheme.primary),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  SectionHeader(
                    title: 'Quick Start',
                    actionLabel: 'All Workouts',
                    onAction: () => context.go('/workout'),
                  ),
                  const SizedBox(height: 12),
                ]),
              ),
            ),

            // Quick action cards
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildListDelegate([
                  _QuickActionCard(
                    emoji: '🏋️',
                    label: 'Weight Lifting',
                    color: AppTheme.workoutColor,
                    onTap: () => context.go('/workout/log?type=weightLifting'),
                  ),
                  _QuickActionCard(
                    emoji: '⚡',
                    label: 'HIIT',
                    color: AppTheme.accent,
                    onTap: () => context.go('/workout/log?type=hiit'),
                  ),
                  _QuickActionCard(
                    emoji: '🧘',
                    label: 'Yoga',
                    color: AppTheme.meditationColor,
                    onTap: () => context.go('/workout/log?type=yoga'),
                  ),
                  _QuickActionCard(
                    emoji: '🌿',
                    label: 'Meditation',
                    color: AppTheme.secondary,
                    onTap: () => context.go('/workout/log?type=meditation'),
                  ),
                ]),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Today's Log
                  SectionHeader(
                    title: 'Today\'s Log',
                    actionLabel: 'Log Meal',
                    onAction: () => context.go('/diet/log'),
                  ),
                  const SizedBox(height: 12),

                  if (todayWorkouts.isEmpty && todayCalories == 0)
                    AppCard(
                      child: Row(
                        children: [
                          const Text('✨', style: TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Text(
                            'Nothing logged yet. Start moving!',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ...todayWorkouts.map((w) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppCard(
                            child: Row(
                              children: [
                                Text(w.type.emoji,
                                    style: const TextStyle(fontSize: 24)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(w.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      Text(
                                          '${w.durationMinutes} min • ${w.type.label}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.check_circle,
                                    color: AppTheme.primary, size: 20),
                              ],
                            ),
                          ),
                        )),
                  ],
                  const SizedBox(height: 24),

                  // Health Focus Areas
                  if (profile?.organFocusAreas.isNotEmpty == true) ...[
                    SectionHeader(
                      title: 'Health Focus',
                      actionLabel: 'Details',
                      onAction: () => context.go('/health'),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 44,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: profile!.organFocusAreas.map((area) {
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppTheme.healthColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: AppTheme.healthColor.withOpacity(0.4)),
                            ),
                            child: Text(area,
                                style: const TextStyle(
                                    color: AppTheme.healthColor, fontSize: 13)),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ]),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _QuickActionCard extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
