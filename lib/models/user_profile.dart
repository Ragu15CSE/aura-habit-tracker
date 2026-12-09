import 'habit.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String avatar; // Avatar emoji or icon identifier e.g. ⚡, 🦊, 🧘, 🦅, 🌊, 🦁, 🚀, 💎
  final String bioOrMantra;
  final List<HabitCategory> focusAreas;
  final String routineStyle; // "Early Riser 🌅", "Mid-day Booster ⚡", "Night Focus 🌙", "Flexible Flow 🌊"
  final int dailyCommitment; // e.g. 3, 5, 7 habits/day
  final int xp;
  final int level;
  final DateTime joinedDate;
  final bool hasCompletedOnboarding;
  final bool notificationsEnabled;
  final bool hapticFeedbackEnabled;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.avatar = '⚡',
    this.bioOrMantra = '1% better every single day.',
    this.focusAreas = const [
      HabitCategory.health,
      HabitCategory.mindfulness,
      HabitCategory.productivity,
    ],
    this.routineStyle = 'Early Riser 🌅',
    this.dailyCommitment = 4,
    this.xp = 0,
    this.level = 1,
    required this.joinedDate,
    this.hasCompletedOnboarding = false,
    this.notificationsEnabled = true,
    this.hapticFeedbackEnabled = true,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? avatar,
    String? bioOrMantra,
    List<HabitCategory>? focusAreas,
    String? routineStyle,
    int? dailyCommitment,
    int? xp,
    int? level,
    DateTime? joinedDate,
    bool? hasCompletedOnboarding,
    bool? notificationsEnabled,
    bool? hapticFeedbackEnabled,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      bioOrMantra: bioOrMantra ?? this.bioOrMantra,
      focusAreas: focusAreas ?? this.focusAreas,
      routineStyle: routineStyle ?? this.routineStyle,
      dailyCommitment: dailyCommitment ?? this.dailyCommitment,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      joinedDate: joinedDate ?? this.joinedDate,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      hapticFeedbackEnabled: hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'bioOrMantra': bioOrMantra,
      'focusAreas': focusAreas.map((f) => f.name).toList(),
      'routineStyle': routineStyle,
      'dailyCommitment': dailyCommitment,
      'xp': xp,
      'level': level,
      'joinedDate': joinedDate.toIso8601String(),
      'hasCompletedOnboarding': hasCompletedOnboarding,
      'notificationsEnabled': notificationsEnabled,
      'hapticFeedbackEnabled': hapticFeedbackEnabled,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, [String? id]) {
    List<HabitCategory> areas = [];
    if (map['focusAreas'] != null) {
      areas = (map['focusAreas'] as List)
          .map((f) => HabitCategory.values.firstWhere(
                (c) => c.name == f || c.label == f,
                orElse: () => HabitCategory.health,
              ))
          .toList();
    }
    if (areas.isEmpty) {
      areas = const [HabitCategory.health, HabitCategory.mindfulness, HabitCategory.productivity];
    }

    return UserProfile(
      id: id ?? map['id']?.toString() ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: map['name']?.toString() ?? 'Aura Member',
      email: map['email']?.toString() ?? '',
      avatar: map['avatar']?.toString() ?? '⚡',
      bioOrMantra: map['bioOrMantra']?.toString() ?? '1% better every single day.',
      focusAreas: areas,
      routineStyle: map['routineStyle']?.toString() ?? 'Early Riser 🌅',
      dailyCommitment: map['dailyCommitment'] as int? ?? 4,
      xp: map['xp'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
      joinedDate: map['joinedDate'] != null
          ? DateTime.tryParse(map['joinedDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      hasCompletedOnboarding: map['hasCompletedOnboarding'] == true,
      notificationsEnabled: map['notificationsEnabled'] != false,
      hapticFeedbackEnabled: map['hapticFeedbackEnabled'] != false,
    );
  }

  // Pre-configured default guest / starter user (used strictly for demo showcase preview)
  static UserProfile get defaultUser => UserProfile(
        id: 'user_alex_01',
        name: 'Alex Rivera',
        email: 'alex.rivera@aura.app',
        avatar: '⚡',
        bioOrMantra: 'Consistency over intensity.',
        focusAreas: const [
          HabitCategory.health,
          HabitCategory.mindfulness,
          HabitCategory.fitness,
        ],
        routineStyle: 'Early Riser 🌅',
        dailyCommitment: 4,
        xp: 1420,
        level: 6,
        joinedDate: DateTime.now().subtract(const Duration(days: 42)),
        hasCompletedOnboarding: true,
      );

  // New blank user starting onboarding
  static UserProfile newGuestUser({String name = 'Aura Explorer', String email = 'explorer@aura.app'}) => UserProfile(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        avatar: '🌱',
        bioOrMantra: '1% better every single day.',
        focusAreas: const [HabitCategory.health, HabitCategory.mindfulness],
        routineStyle: 'Early Riser 🌅',
        dailyCommitment: 3,
        xp: 0,
        level: 1,
        joinedDate: DateTime.now(),
        hasCompletedOnboarding: false,
      );

  // New Google / Gmail user starting onboarding
  static UserProfile newGoogleUser({
    required String email,
    String? displayName,
  }) {
    String name = displayName ?? '';
    if (name.trim().isEmpty) {
      if (email.contains('@')) {
        final raw = email.split('@').first.replaceAll(RegExp(r'[._-]'), ' ').trim();
        name = raw.split(' ').map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + (word.length > 1 ? word.substring(1).toLowerCase() : '');
        }).join(' ');
      }
      if (name.isEmpty) name = 'Aura Member';
    }

    return UserProfile(
      id: 'google_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      avatar: '🌱',
      bioOrMantra: 'Building healthy habits, one day at a time.',
      focusAreas: const [
        HabitCategory.health,
        HabitCategory.mindfulness,
        HabitCategory.productivity,
      ],
      routineStyle: 'Early Riser 🌅',
      dailyCommitment: 3,
      xp: 0,
      level: 1,
      joinedDate: DateTime.now(),
      hasCompletedOnboarding: false,
    );
  }

  // Factory constructor from authenticated Firebase User
  factory UserProfile.fromFirebaseUser(
    dynamic firebaseUser, {
    bool hasCompletedOnboarding = false,
  }) {
    final email = firebaseUser.email ?? 'user@aura.app';
    String displayName = firebaseUser.displayName ?? '';
    if (displayName.trim().isEmpty) {
      if (email.contains('@')) {
        final raw = email.split('@').first.replaceAll(RegExp(r'[._-]'), ' ').trim();
        displayName = raw.split(' ').map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + (word.length > 1 ? word.substring(1).toLowerCase() : '');
        }).join(' ');
      }
      if (displayName.isEmpty) displayName = 'Aura Member';
    }

    return UserProfile(
      id: firebaseUser.uid ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: displayName,
      email: email,
      avatar: '🌱',
      bioOrMantra: 'Building healthy habits, one day at a time.',
      focusAreas: const [
        HabitCategory.health,
        HabitCategory.mindfulness,
        HabitCategory.productivity,
      ],
      routineStyle: 'Early Riser 🌅',
      dailyCommitment: 3,
      xp: 0,
      level: 1,
      joinedDate: firebaseUser.metadata?.creationTime ?? DateTime.now(),
      hasCompletedOnboarding: hasCompletedOnboarding,
    );
  }

  // Available Avatar badges for selection
  static const List<Map<String, String>> availableAvatars = [
    {'id': '⚡', 'label': 'Momentum', 'desc': 'Unstoppable drive'},
    {'id': '🦊', 'label': 'Focus', 'desc': 'Sharp & adaptive'},
    {'id': '🧘', 'label': 'Zen', 'desc': 'Calm & centered'},
    {'id': '🦅', 'label': 'Visionary', 'desc': 'High perspective'},
    {'id': '🌊', 'label': 'Flow', 'desc': 'Effortless rhythm'},
    {'id': '🦁', 'label': 'Courage', 'desc': 'Bold execution'},
    {'id': '🚀', 'label': 'Growth', 'desc': 'Rapid ascension'},
    {'id': '💎', 'label': 'Resilience', 'desc': 'Unbreakable'},
  ];
}
