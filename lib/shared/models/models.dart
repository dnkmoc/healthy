import 'dart:convert';

class UserProfile {
  final String id;
  final String name;
  final int age;
  final double weightKg;
  final double heightCm;
  final String gender;
  final List<String> fitnessGoals;
  final List<String> organFocusAreas;
  final String activityLevel;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.weightKg,
    required this.heightCm,
    required this.gender,
    required this.fitnessGoals,
    required this.organFocusAreas,
    required this.activityLevel,
    required this.createdAt,
  });

  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'age': age,
    'weightKg': weightKg,
    'heightCm': heightCm,
    'gender': gender,
    'fitnessGoals': fitnessGoals,
    'organFocusAreas': organFocusAreas,
    'activityLevel': activityLevel,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    id: j['id'],
    name: j['name'],
    age: j['age'],
    weightKg: (j['weightKg'] as num).toDouble(),
    heightCm: (j['heightCm'] as num).toDouble(),
    gender: j['gender'],
    fitnessGoals: List<String>.from(j['fitnessGoals']),
    organFocusAreas: List<String>.from(j['organFocusAreas']),
    activityLevel: j['activityLevel'],
    createdAt: DateTime.parse(j['createdAt']),
  );

  UserProfile copyWith({
    String? name,
    int? age,
    double? weightKg,
    double? heightCm,
    String? gender,
    List<String>? fitnessGoals,
    List<String>? organFocusAreas,
    String? activityLevel,
  }) => UserProfile(
    id: id,
    name: name ?? this.name,
    age: age ?? this.age,
    weightKg: weightKg ?? this.weightKg,
    heightCm: heightCm ?? this.heightCm,
    gender: gender ?? this.gender,
    fitnessGoals: fitnessGoals ?? this.fitnessGoals,
    organFocusAreas: organFocusAreas ?? this.organFocusAreas,
    activityLevel: activityLevel ?? this.activityLevel,
    createdAt: createdAt,
  );
}

class ChatMessage {
  final String id;
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  bool get isUser => role == 'user';

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'],
    role: j['role'],
    content: j['content'],
    timestamp: DateTime.parse(j['timestamp']),
  );
}

enum WorkoutType { weightLifting, hiit, yoga, meditation, cardio, stretching }

extension WorkoutTypeExt on WorkoutType {
  String get label {
    switch (this) {
      case WorkoutType.weightLifting: return 'Weight Lifting';
      case WorkoutType.hiit: return 'HIIT';
      case WorkoutType.yoga: return 'Yoga';
      case WorkoutType.meditation: return 'Meditation';
      case WorkoutType.cardio: return 'Cardio';
      case WorkoutType.stretching: return 'Stretching';
    }
  }

  String get emoji {
    switch (this) {
      case WorkoutType.weightLifting: return '🏋️';
      case WorkoutType.hiit: return '⚡';
      case WorkoutType.yoga: return '🧘';
      case WorkoutType.meditation: return '🌿';
      case WorkoutType.cardio: return '🏃';
      case WorkoutType.stretching: return '🤸';
    }
  }
}

class WorkoutExercise {
  final String name;
  final int? sets;
  final int? reps;
  final int? durationSeconds;
  final String? notes;
  bool completed;

  WorkoutExercise({
    required this.name,
    this.sets,
    this.reps,
    this.durationSeconds,
    this.notes,
    this.completed = false,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'sets': sets,
    'reps': reps,
    'durationSeconds': durationSeconds,
    'notes': notes,
    'completed': completed,
  };

  factory WorkoutExercise.fromJson(Map<String, dynamic> j) => WorkoutExercise(
    name: j['name'],
    sets: j['sets'],
    reps: j['reps'],
    durationSeconds: j['durationSeconds'],
    notes: j['notes'],
    completed: j['completed'] ?? false,
  );
}

class WorkoutSession {
  final String id;
  final WorkoutType type;
  final String title;
  final DateTime date;
  final int durationMinutes;
  final List<WorkoutExercise> exercises;
  final int? caloriesBurned;
  final String? notes;
  final bool completed;

  const WorkoutSession({
    required this.id,
    required this.type,
    required this.title,
    required this.date,
    required this.durationMinutes,
    required this.exercises,
    this.caloriesBurned,
    this.notes,
    this.completed = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'date': date.toIso8601String(),
    'durationMinutes': durationMinutes,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'caloriesBurned': caloriesBurned,
    'notes': notes,
    'completed': completed,
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
    id: j['id'],
    type: WorkoutType.values.firstWhere((t) => t.name == j['type'],
        orElse: () => WorkoutType.weightLifting),
    title: j['title'],
    date: DateTime.parse(j['date']),
    durationMinutes: j['durationMinutes'],
    exercises: (j['exercises'] as List)
        .map((e) => WorkoutExercise.fromJson(e))
        .toList(),
    caloriesBurned: j['caloriesBurned'],
    notes: j['notes'],
    completed: j['completed'] ?? false,
  );
}

class MealEntry {
  final String id;
  final String name;
  final DateTime date;
  final String mealType; // breakfast, lunch, dinner, snack
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String? notes;

  const MealEntry({
    required this.id,
    required this.name,
    required this.date,
    required this.mealType,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'date': date.toIso8601String(),
    'mealType': mealType,
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'notes': notes,
  };

  factory MealEntry.fromJson(Map<String, dynamic> j) => MealEntry(
    id: j['id'],
    name: j['name'],
    date: DateTime.parse(j['date']),
    mealType: j['mealType'],
    calories: j['calories'],
    proteinG: (j['proteinG'] as num).toDouble(),
    carbsG: (j['carbsG'] as num).toDouble(),
    fatG: (j['fatG'] as num).toDouble(),
    notes: j['notes'],
  );
}

class HealthPlan {
  final String id;
  final String title;
  final String content;
  final String planType; // 'workout', 'diet', 'health'
  final DateTime createdAt;
  bool isActive;

  HealthPlan({
    required this.id,
    required this.title,
    required this.content,
    required this.planType,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'planType': planType,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };

  factory HealthPlan.fromJson(Map<String, dynamic> j) => HealthPlan(
    id: j['id'],
    title: j['title'],
    content: j['content'],
    planType: j['planType'],
    createdAt: DateTime.parse(j['createdAt']),
    isActive: j['isActive'] ?? true,
  );
}
