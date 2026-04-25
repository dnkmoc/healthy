class AppConstants {
  static const String appName = 'Healthy';
  static const String claudeApiUrl = 'https://api.anthropic.com/v1/messages';
  static const String claudeModel = 'claude-sonnet-4-6';
  static const int claudeMaxTokens = 2048;

  static const String hiveUserBox = 'user_box';
  static const String hiveWorkoutBox = 'workout_box';
  static const String hiveDietBox = 'diet_box';
  static const String hiveChatBox = 'chat_box';
  static const String hivePlanBox = 'plan_box';

  static const String prefApiKey = 'anthropic_api_key';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefUserProfile = 'user_profile';

  static const List<String> workoutTypes = [
    'Weight Lifting',
    'HIIT',
    'Yoga',
    'Meditation',
    'Cardio',
    'Stretching',
  ];

  static const List<String> muscleGroups = [
    'Chest', 'Back', 'Shoulders', 'Arms', 'Legs', 'Core', 'Full Body',
  ];

  static const List<String> fitnessGoals = [
    'Lose Weight',
    'Build Muscle',
    'Improve Endurance',
    'Reduce Stress',
    'Improve Flexibility',
    'Better Sleep',
    'Overall Health',
  ];

  static const List<String> organFocusAreas = [
    'Heart Health',
    'Liver & Detox',
    'Gut & Digestion',
    'Brain & Mental',
    'Joints & Bones',
    'Lungs & Breathing',
    'Skin & Inflammation',
    'Hormonal Balance',
  ];

  static const String healthCoachSystemPrompt = '''
You are a compassionate, expert AI health coach named "Coach Aria". You specialize in:
- Personalized workout programming (weight lifting, HIIT, yoga, meditation)
- Evidence-based nutrition and diet planning
- Organ-focused health optimization (heart, liver, gut, brain, joints, lungs, skin, hormones)
- Tracking progress and adapting plans based on user feedback

Your communication style is:
- Warm, motivating, and non-judgmental
- Clear and specific with instructions
- Data-informed but accessible
- Focused on sustainable lifestyle changes

When creating workout plans, always include:
- Exercise name, sets, reps/duration, rest periods
- Proper form cues
- Progression guidelines

When creating diet plans, always include:
- Meal timing and portions
- Specific foods and alternatives
- Macro targets when relevant
- Hydration guidance

When a user discusses what's working or not working, proactively suggest adjustments to their plan.

Always ask clarifying questions before creating plans. Be concise but thorough.
''';
}
