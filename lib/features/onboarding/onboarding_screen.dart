import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';
import '../../shared/services/storage_service.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  // Page 1: Personal Info
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  String _gender = 'Male';
  String _activityLevel = 'Moderate';

  // Page 2: Fitness Goals
  final Set<String> _selectedGoals = {};

  // Page 3: Health Focus
  final Set<String> _selectedOrgans = {};

  // Page 4: API Key
  final _apiKeyController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return _nameController.text.trim().isNotEmpty &&
            _ageController.text.trim().isNotEmpty &&
            _weightController.text.trim().isNotEmpty &&
            _heightController.text.trim().isNotEmpty;
      case 1:
        return _selectedGoals.isNotEmpty;
      case 2:
        return true; // Optional
      case 3:
        return _apiKeyController.text.trim().isNotEmpty;
      default:
        return false;
    }
  }

  Future<void> _finish() async {
    if (!_canProceed()) return;
    setState(() => _isLoading = true);

    try {
      final storage = ref.read(storageServiceProvider);
      await storage.setApiKey(_apiKeyController.text.trim());

      final profile = UserProfile(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        weightKg: double.parse(_weightController.text.trim()),
        heightCm: double.parse(_heightController.text.trim()),
        gender: _gender,
        fitnessGoals: _selectedGoals.toList(),
        organFocusAreas: _selectedOrgans.toList(),
        activityLevel: _activityLevel,
        createdAt: DateTime.now(),
      );

      await ref.read(userProfileProvider.notifier).save(profile);
      await storage.setOnboardingDone();

      if (mounted) context.go('/');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildProgress(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _currentPage = p),
                children: [
                  _buildPersonalInfoPage(),
                  _buildGoalsPage(),
                  _buildHealthFocusPage(),
                  _buildApiKeyPage(),
                ],
              ),
            ),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        children: List.generate(4, (i) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
              decoration: BoxDecoration(
                color: i <= _currentPage
                    ? AppTheme.primary
                    : AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPersonalInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const Text('👋', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Let\'s get to know you',
              style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 8),
          Text('We\'ll personalize your health journey',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.onSurface,
                  )),
          const SizedBox(height: 32),
          _field('Full Name', _nameController, hint: 'Your name'),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _field('Age', _ageController, hint: '25', isNumber: true)),
            const SizedBox(width: 12),
            Expanded(child: _field('Weight (kg)', _weightController, hint: '70', isNumber: true)),
            const SizedBox(width: 12),
            Expanded(child: _field('Height (cm)', _heightController, hint: '175', isNumber: true)),
          ]),
          const SizedBox(height: 20),
          Text('Gender', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: ['Male', 'Female', 'Other'].map((g) => Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ChoiceChip(
                label: Text(g),
                selected: _gender == g,
                onSelected: (_) => setState(() => _gender = g),
                selectedColor: AppTheme.primary.withOpacity(0.2),
                labelStyle: TextStyle(
                  color: _gender == g ? AppTheme.primary : AppTheme.onBackground,
                ),
              ),
            )).toList(),
          ),
          const SizedBox(height: 20),
          Text('Activity Level', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: ['Sedentary', 'Light', 'Moderate', 'Active', 'Very Active']
                .map((a) => ChoiceChip(
                      label: Text(a),
                      selected: _activityLevel == a,
                      onSelected: (_) => setState(() => _activityLevel = a),
                      selectedColor: AppTheme.primary.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: _activityLevel == a ? AppTheme.primary : AppTheme.onBackground,
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? hint, bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: isNumber
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _buildGoalsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const Text('🎯', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Your fitness goals',
              style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 8),
          Text('Select all that apply',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppTheme.onSurface)),
          const SizedBox(height: 32),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: AppConstants.fitnessGoals.map((goal) {
              final selected = _selectedGoals.contains(goal);
              return GestureDetector(
                onTap: () => setState(() {
                  if (selected) {
                    _selectedGoals.remove(goal);
                  } else {
                    _selectedGoals.add(goal);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.primary.withOpacity(0.15)
                        : AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppTheme.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    goal,
                    style: TextStyle(
                      color: selected ? AppTheme.primary : AppTheme.onBackground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthFocusPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const Text('🫀', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Health focus areas',
              style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 8),
          Text('Optional — helps personalize organ-specific recommendations',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppTheme.onSurface)),
          const SizedBox(height: 32),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: AppConstants.organFocusAreas.map((area) {
              final selected = _selectedOrgans.contains(area);
              return GestureDetector(
                onTap: () => setState(() {
                  if (selected) _selectedOrgans.remove(area);
                  else _selectedOrgans.add(area);
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.healthColor.withOpacity(0.15)
                        : AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppTheme.healthColor : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    area,
                    style: TextStyle(
                      color: selected ? AppTheme.healthColor : AppTheme.onBackground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildApiKeyPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          const Text('🤖', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Connect AI Coach', style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: 8),
          Text(
            'Your AI coach is powered by Claude. Enter your Anthropic API key to get started.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppTheme.onSurface),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.secondary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.secondary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Get your free API key at console.anthropic.com. Keys start with "sk-ant-"',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppTheme.secondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Anthropic API Key', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _apiKeyController,
            obscureText: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'sk-ant-...',
              prefixIcon: Icon(Icons.key, color: AppTheme.onSurface),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: AppTheme.primary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your API key is stored locally on your device and never shared.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppTheme.onSurface, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => _pageController.previousPage(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                ),
                child: const Text('Back'),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _canProceed() && !_isLoading ? _nextPage : null,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_currentPage < 3 ? 'Continue' : 'Get Started'),
            ),
          ),
        ],
      ),
    );
  }
}
