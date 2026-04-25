import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'storage_service.dart';
import 'claude_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('StorageService must be initialized before use');
});

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile?>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return UserProfileNotifier(storage);
});

class UserProfileNotifier extends StateNotifier<UserProfile?> {
  final StorageService _storage;

  UserProfileNotifier(this._storage) : super(_storage.userProfile);

  Future<void> save(UserProfile profile) async {
    await _storage.saveUserProfile(profile);
    state = profile;
  }

  Future<void> update({
    String? name,
    int? age,
    double? weightKg,
    double? heightCm,
    String? gender,
    List<String>? fitnessGoals,
    List<String>? organFocusAreas,
    String? activityLevel,
  }) async {
    if (state == null) return;
    final updated = state!.copyWith(
      name: name,
      age: age,
      weightKg: weightKg,
      heightCm: heightCm,
      gender: gender,
      fitnessGoals: fitnessGoals,
      organFocusAreas: organFocusAreas,
      activityLevel: activityLevel,
    );
    await save(updated);
  }
}

// Chat
final chatMessagesProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return ChatNotifier(storage);
});

final isChatLoadingProvider = StateProvider<bool>((ref) => false);

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final StorageService _storage;

  ChatNotifier(this._storage) : super(_storage.getChatMessages());

  Future<void> addMessage(ChatMessage message) async {
    state = [...state, message];
    await _storage.saveChatMessages(state);
  }

  Future<void> clear() async {
    state = [];
    await _storage.clearChatMessages();
  }
}

// Workout Sessions
final workoutSessionsProvider =
    StateNotifierProvider<WorkoutNotifier, List<WorkoutSession>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return WorkoutNotifier(storage);
});

class WorkoutNotifier extends StateNotifier<List<WorkoutSession>> {
  final StorageService _storage;

  WorkoutNotifier(this._storage) : super(_storage.getWorkoutSessions());

  Future<void> save(WorkoutSession session) async {
    await _storage.saveWorkoutSession(session);
    state = _storage.getWorkoutSessions();
  }

  Future<void> delete(String id) async {
    await _storage.deleteWorkoutSession(id);
    state = _storage.getWorkoutSessions();
  }
}

// Diet / Meals
final mealEntriesProvider = StateNotifierProvider<MealNotifier, List<MealEntry>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return MealNotifier(storage);
});

class MealNotifier extends StateNotifier<List<MealEntry>> {
  final StorageService _storage;

  MealNotifier(this._storage) : super(_storage.getMealEntries());

  Future<void> save(MealEntry entry) async {
    await _storage.saveMealEntry(entry);
    state = _storage.getMealEntries();
  }

  Future<void> delete(String id) async {
    await _storage.deleteMealEntry(id);
    state = _storage.getMealEntries();
  }
}

// Health Plans
final healthPlansProvider = StateNotifierProvider<PlanNotifier, List<HealthPlan>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return PlanNotifier(storage);
});

class PlanNotifier extends StateNotifier<List<HealthPlan>> {
  final StorageService _storage;

  PlanNotifier(this._storage) : super(_storage.getHealthPlans());

  Future<void> save(HealthPlan plan) async {
    await _storage.saveHealthPlan(plan);
    state = _storage.getHealthPlans();
  }
}

// Claude Service - depends on API key from storage
final claudeServiceProvider = Provider<ClaudeService?>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final key = storage.apiKey;
  if (key == null || key.isEmpty) return null;
  return ClaudeService(key);
});

// Today's stats
final todayWorkoutsProvider = Provider<List<WorkoutSession>>((ref) {
  final sessions = ref.watch(workoutSessionsProvider);
  final today = DateTime.now();
  return sessions.where((s) =>
    s.date.year == today.year &&
    s.date.month == today.month &&
    s.date.day == today.day
  ).toList();
});

final todayCaloriesProvider = Provider<int>((ref) {
  final meals = ref.watch(mealEntriesProvider);
  final today = DateTime.now();
  return meals
      .where((m) =>
          m.date.year == today.year &&
          m.date.month == today.month &&
          m.date.day == today.day)
      .fold(0, (sum, m) => sum + m.calories);
});

final weeklyWorkoutCountProvider = Provider<int>((ref) {
  final sessions = ref.watch(workoutSessionsProvider);
  final now = DateTime.now();
  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  return sessions.where((s) => s.date.isAfter(weekStart)).length;
});
