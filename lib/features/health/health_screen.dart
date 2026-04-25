import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';
import '../../shared/widgets/common_widgets.dart';

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final plans = ref.watch(healthPlansProvider);
    final healthPlans = plans.where((p) => p.planType == 'health').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Focus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: () => context.go('/chat'),
            tooltip: 'Ask Coach Aria',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Organ focus areas
            if (profile?.organFocusAreas.isNotEmpty == true) ...[
              Text('Your Focus Areas',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...profile!.organFocusAreas.map((area) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OrganCard(area: area, onLearnMore: () {
                      context.go('/chat');
                    }),
                  )),
              const SizedBox(height: 24),
            ] else ...[
              AppCard(
                child: Column(
                  children: [
                    const Text('🫀', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text('Set your health focus areas',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Add organ-specific focus areas in your profile to get personalized recommendations.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 180,
                      child: ElevatedButton(
                        onPressed: () => context.go('/profile'),
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 44)),
                        child: const Text('Update Profile'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Health Plans
            SectionHeader(
              title: 'Health Plans',
              actionLabel: '+ Get Plan',
              onAction: () => context.go('/chat'),
            ),
            const SizedBox(height: 12),

            if (healthPlans.isEmpty)
              const EmptyState(
                emoji: '📋',
                title: 'No health plans yet',
                subtitle: 'Chat with Coach Aria to get a personalized health plan',
              )
            else
              ...healthPlans.map((plan) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PlanCard(plan: plan),
                  )),

            const SizedBox(height: 24),

            // General health resources
            Text('Wellness Pillars',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ..._wellnessPillars.map((pillar) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _WellnessPillarCard(pillar: pillar),
                )),
          ],
        ),
      ),
    );
  }

  static const _wellnessPillars = [
    {
      'icon': '💧',
      'title': 'Hydration',
      'tip': 'Aim for 8 glasses (2L) of water daily. Proper hydration supports every organ system.',
      'color': 0xFF3498DB,
    },
    {
      'icon': '😴',
      'title': 'Sleep',
      'tip': '7-9 hours of quality sleep is essential for muscle recovery, hormone balance, and brain health.',
      'color': 0xFF9B59B6,
    },
    {
      'icon': '🧘',
      'title': 'Stress Management',
      'tip': 'Chronic stress raises cortisol and harms your heart, gut, and immune system. Daily meditation helps.',
      'color': 0xFF27AE60,
    },
    {
      'icon': '🌞',
      'title': 'Sunlight & Vitamin D',
      'tip': '15-20 min of morning sunlight boosts mood, bone density, and immune function.',
      'color': 0xFFF39C12,
    },
    {
      'icon': '🥦',
      'title': 'Anti-Inflammatory Diet',
      'tip': 'Colorful vegetables, omega-3s, and reduced processed sugar lower systemic inflammation.',
      'color': 0xFF2ECC71,
    },
  ];
}

class _OrganCard extends StatelessWidget {
  final String area;
  final VoidCallback onLearnMore;

  const _OrganCard({required this.area, required this.onLearnMore});

  static const _recommendations = {
    'Heart Health': {
      'emoji': '❤️',
      'tips': ['30 min cardio 5x/week', 'Limit sodium < 2300mg/day', 'Omega-3 fatty acids daily', 'Manage stress levels'],
      'color': 0xFFE74C3C,
    },
    'Liver & Detox': {
      'emoji': '🫁',
      'tips': ['Limit alcohol consumption', 'Eat cruciferous vegetables', 'Stay well-hydrated', 'Avoid processed foods'],
      'color': 0xFF8B4513,
    },
    'Gut & Digestion': {
      'emoji': '🦠',
      'tips': ['Probiotic-rich foods daily', '25-30g fiber per day', 'Eat slowly, chew well', 'Reduce stress triggers'],
      'color': 0xFF27AE60,
    },
    'Brain & Mental': {
      'emoji': '🧠',
      'tips': ['Omega-3s (fish, walnuts)', 'Regular aerobic exercise', 'Quality sleep 7-9 hrs', 'Meditation 10+ min/day'],
      'color': 0xFF9B59B6,
    },
    'Joints & Bones': {
      'emoji': '🦴',
      'tips': ['Calcium + Vitamin D daily', 'Low-impact exercise', 'Collagen-rich foods', 'Anti-inflammatory diet'],
      'color': 0xFF95A5A6,
    },
    'Lungs & Breathing': {
      'emoji': '🫁',
      'tips': ['Diaphragmatic breathing', 'Regular cardio exercise', 'Indoor air quality', 'Avoid pollutants'],
      'color': 0xFF3498DB,
    },
    'Skin & Inflammation': {
      'emoji': '✨',
      'tips': ['Antioxidant-rich diet', 'SPF 30+ daily', 'Collagen + Vitamin C', 'Hydration & sleep'],
      'color': 0xFFE67E22,
    },
    'Hormonal Balance': {
      'emoji': '⚗️',
      'tips': ['Balanced macros', 'Strength training', 'Stress reduction', 'Quality sleep'],
      'color': 0xFFF39C12,
    },
  };

  @override
  Widget build(BuildContext context) {
    final data = _recommendations[area];
    if (data == null) return const SizedBox.shrink();

    final color = Color(data['color'] as int);
    final tips = data['tips'] as List<String>;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(data['emoji'] as String,
                    style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(area,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              TextButton(
                onPressed: onLearnMore,
                style: TextButton.styleFrom(
                    foregroundColor: color,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32)),
                child: const Text('Ask AI'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tips
                .map((tip) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withOpacity(0.2)),
                      ),
                      child: Text(tip,
                          style: TextStyle(color: color, fontSize: 12)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final HealthPlan plan;

  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(plan.title,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              if (plan.isActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Active',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            plan.content.length > 150
                ? '${plan.content.substring(0, 150)}...'
                : plan.content,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _WellnessPillarCard extends StatefulWidget {
  final Map<String, dynamic> pillar;
  const _WellnessPillarCard({required this.pillar});

  @override
  State<_WellnessPillarCard> createState() => _WellnessPillarCardState();
}

class _WellnessPillarCardState extends State<_WellnessPillarCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.pillar['color'] as int);
    return AppCard(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.pillar['icon'] as String,
              style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.pillar['title'] as String,
                    style: Theme.of(context).textTheme.titleMedium),
                if (_expanded) ...[
                  const SizedBox(height: 6),
                  Text(widget.pillar['tip'] as String,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(height: 1.5)),
                ],
              ],
            ),
          ),
          Icon(
            _expanded ? Icons.expand_less : Icons.expand_more,
            color: color,
          ),
        ],
      ),
    );
  }
}
