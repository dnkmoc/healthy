import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../../core/constants/app_constants.dart';

class StorageService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // API Key
  String? get apiKey => _prefs.getString(AppConstants.prefApiKey);
  Future<void> setApiKey(String key) => _prefs.setString(AppConstants.prefApiKey, key);

  // Onboarding
  bool get onboardingDone => _prefs.getBool(AppConstants.prefOnboardingDone) ?? false;
  Future<void> setOnboardingDone() => _prefs.setBool(AppConstants.prefOnboardingDone, true);

  // User Profile
  UserProfile? get userProfile {
    final json = _prefs.getString(AppConstants.prefUserProfile);
    if (json == null) return null;
    return UserProfile.fromJson(jsonDecode(json));
  }

  Future<void> saveUserProfile(UserProfile profile) =>
      _prefs.setString(AppConstants.prefUserProfile, jsonEncode(profile.toJson()));

  // Chat Messages
  List<ChatMessage> getChatMessages() {
    final json = _prefs.getString('chat_messages');
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => ChatMessage.fromJson(e)).toList();
  }

  Future<void> saveChatMessages(List<ChatMessage> messages) =>
      _prefs.setString('chat_messages', jsonEncode(messages.map((m) => m.toJson()).toList()));

  Future<void> clearChatMessages() => _prefs.remove('chat_messages');

  // Workout Sessions
  List<WorkoutSession> getWorkoutSessions() {
    final json = _prefs.getString('workout_sessions');
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => WorkoutSession.fromJson(e)).toList();
  }

  Future<void> saveWorkoutSession(WorkoutSession session) {
    final sessions = getWorkoutSessions();
    final idx = sessions.indexWhere((s) => s.id == session.id);
    if (idx >= 0) {
      sessions[idx] = session;
    } else {
      sessions.insert(0, session);
    }
    return _prefs.setString(
        'workout_sessions', jsonEncode(sessions.map((s) => s.toJson()).toList()));
  }

  Future<void> deleteWorkoutSession(String id) {
    final sessions = getWorkoutSessions()..removeWhere((s) => s.id == id);
    return _prefs.setString(
        'workout_sessions', jsonEncode(sessions.map((s) => s.toJson()).toList()));
  }

  // Meal Entries
  List<MealEntry> getMealEntries() {
    final json = _prefs.getString('meal_entries');
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => MealEntry.fromJson(e)).toList();
  }

  Future<void> saveMealEntry(MealEntry entry) {
    final entries = getMealEntries();
    final idx = entries.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      entries[idx] = entry;
    } else {
      entries.insert(0, entry);
    }
    return _prefs.setString(
        'meal_entries', jsonEncode(entries.map((e) => e.toJson()).toList()));
  }

  Future<void> deleteMealEntry(String id) {
    final entries = getMealEntries()..removeWhere((e) => e.id == id);
    return _prefs.setString(
        'meal_entries', jsonEncode(entries.map((e) => e.toJson()).toList()));
  }

  // Health Plans
  List<HealthPlan> getHealthPlans() {
    final json = _prefs.getString('health_plans');
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => HealthPlan.fromJson(e)).toList();
  }

  Future<void> saveHealthPlan(HealthPlan plan) {
    final plans = getHealthPlans();
    final idx = plans.indexWhere((p) => p.id == plan.id);
    if (idx >= 0) {
      plans[idx] = plan;
    } else {
      plans.insert(0, plan);
    }
    return _prefs.setString(
        'health_plans', jsonEncode(plans.map((p) => p.toJson()).toList()));
  }
}
