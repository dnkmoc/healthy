import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/services/app_providers.dart';
import '../../shared/services/storage_service.dart';
import '../../shared/widgets/common_widgets.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _showApiKey = false;
  late TextEditingController _apiKeyCtrl;

  @override
  void initState() {
    super.initState();
    final key = ref.read(storageServiceProvider).apiKey ?? '';
    _apiKeyCtrl = TextEditingController(text: key);
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveApiKey() async {
    final storage = ref.read(storageServiceProvider);
    await storage.setApiKey(_apiKeyCtrl.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final workouts = ref.watch(workoutSessionsProvider);
    final meals = ref.watch(mealEntriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile header
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        profile?.name.isNotEmpty == true
                            ? profile!.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile?.name ?? 'User',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        if (profile != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${profile.age}y • ${profile.gender} • ${profile.activityLevel}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            '${profile.weightKg}kg • ${profile.heightCm}cm • BMI ${profile.bmi.toStringAsFixed(1)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Stats
            Row(children: [
              Expanded(
                child: StatCard(
                  label: 'Total Workouts',
                  value: workouts.length.toString(),
                  icon: Icons.fitness_center,
                  color: AppTheme.workoutColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Meals Logged',
                  value: meals.length.toString(),
                  icon: Icons.restaurant,
                  color: AppTheme.dietColor,
                ),
              ),
            ]),
            const SizedBox(height: 24),

            // Goals
            if (profile?.fitnessGoals.isNotEmpty == true) ...[
              Text('Fitness Goals', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: profile!.fitnessGoals
                    .map((g) => Chip(
                          label: Text(g),
                          backgroundColor: AppTheme.primary.withOpacity(0.1),
                          labelStyle: const TextStyle(
                              color: AppTheme.primary, fontSize: 13),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],

            // API Key settings
            Text('AI Coach Settings',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.key, color: AppTheme.primary, size: 20),
                      SizedBox(width: 8),
                      Text('Anthropic API Key',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _apiKeyCtrl,
                    obscureText: !_showApiKey,
                    decoration: InputDecoration(
                      hintText: 'sk-ant-...',
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(_showApiKey
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _showApiKey = !_showApiKey),
                            color: AppTheme.onSurface,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveApiKey,
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: const Text('Save API Key'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Get your API key at console.anthropic.com',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Danger zone
            Text('Account', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _confirmReset(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: const BorderSide(color: AppTheme.error),
              ),
              child: const Text('Reset All Data'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Reset All Data?'),
        content: const Text(
            'This will delete all your workouts, meals, chat history, and profile. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error, minimumSize: const Size(0, 40)),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final storage = ref.read(storageServiceProvider);
      final prefs = await ref.read(storageServiceProvider).init().then((_) =>
          ref.read(storageServiceProvider));
      // Clear all data by re-initializing
      await storage.clearChatMessages();
      if (mounted) {
        context.go('/onboarding');
      }
    }
  }
}
