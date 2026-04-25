import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/models/models.dart';
import '../../shared/services/app_providers.dart';

class LogMealScreen extends ConsumerStatefulWidget {
  const LogMealScreen({super.key});

  @override
  ConsumerState<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends ConsumerState<LogMealScreen> {
  final _nameCtrl = TextEditingController();
  final _calsCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mealType = 'lunch';
  bool _isSaving = false;

  static const _quickMeals = [
    {'name': 'Chicken Breast (150g)', 'calories': 248, 'protein': 46.5, 'carbs': 0.0, 'fat': 5.4},
    {'name': 'Brown Rice (1 cup)', 'calories': 218, 'protein': 4.5, 'carbs': 45.8, 'fat': 1.6},
    {'name': 'Broccoli (1 cup)', 'calories': 55, 'protein': 3.7, 'carbs': 11.2, 'fat': 0.6},
    {'name': 'Egg (1 large)', 'calories': 78, 'protein': 6.3, 'carbs': 0.6, 'fat': 5.0},
    {'name': 'Greek Yogurt (170g)', 'calories': 100, 'protein': 17.0, 'carbs': 6.0, 'fat': 0.7},
    {'name': 'Banana (medium)', 'calories': 105, 'protein': 1.3, 'carbs': 27.0, 'fat': 0.4},
    {'name': 'Oatmeal (1 cup)', 'calories': 166, 'protein': 5.9, 'carbs': 28.1, 'fat': 3.6},
    {'name': 'Salmon (100g)', 'calories': 208, 'protein': 20.0, 'carbs': 0.0, 'fat': 13.0},
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calsCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _fillQuickMeal(Map<String, dynamic> meal) {
    setState(() {
      _nameCtrl.text = meal['name'];
      _calsCtrl.text = meal['calories'].toString();
      _proteinCtrl.text = (meal['protein'] as double).toStringAsFixed(1);
      _carbsCtrl.text = (meal['carbs'] as double).toStringAsFixed(1);
      _fatCtrl.text = (meal['fat'] as double).toStringAsFixed(1);
    });
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _calsCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);

    final entry = MealEntry(
      id: const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      date: DateTime.now(),
      mealType: _mealType,
      calories: int.tryParse(_calsCtrl.text) ?? 0,
      proteinG: double.tryParse(_proteinCtrl.text) ?? 0,
      carbsG: double.tryParse(_carbsCtrl.text) ?? 0,
      fatG: double.tryParse(_fatCtrl.text) ?? 0,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    await ref.read(mealEntriesProvider.notifier).save(entry);
    if (mounted) {
      context.go('/diet');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal logged!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Meal'),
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
            // Meal type selector
            Text('Meal Type', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: ['breakfast', 'lunch', 'dinner', 'snack'].map((type) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_capitalize(type)),
                    selected: _mealType == type,
                    onSelected: (_) => setState(() => _mealType = type),
                    selectedColor: AppTheme.dietColor.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: _mealType == type ? AppTheme.dietColor : AppTheme.onBackground,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Quick picks
            Text('Quick Add', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _quickMeals.length,
                itemBuilder: (ctx, i) {
                  final m = _quickMeals[i];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(m['name'] as String,
                          style: const TextStyle(fontSize: 12)),
                      backgroundColor: AppTheme.surfaceVariant,
                      onPressed: () => _fillQuickMeal(m),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Name field
            _inputField('Food / Meal Name', _nameCtrl, hint: 'e.g. Grilled Chicken'),
            const SizedBox(height: 12),

            // Calories
            _inputField('Calories (kcal)', _calsCtrl, isNumber: true, hint: '0'),
            const SizedBox(height: 12),

            // Macros row
            Row(children: [
              Expanded(child: _inputField('Protein (g)', _proteinCtrl, isNumber: true, hint: '0')),
              const SizedBox(width: 8),
              Expanded(child: _inputField('Carbs (g)', _carbsCtrl, isNumber: true, hint: '0')),
              const SizedBox(width: 8),
              Expanded(child: _inputField('Fat (g)', _fatCtrl, isNumber: true, hint: '0')),
            ]),
            const SizedBox(height: 12),

            _inputField('Notes (optional)', _notesCtrl, hint: 'Any notes...', maxLines: 2),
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
                  : const Text('Log Meal'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl,
      {String? hint, bool isNumber = false, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: isNumber
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  String _capitalize(String s) => s[0].toUpperCase() + s.substring(1);
}
