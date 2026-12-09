import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum HabitType {
  boolean, // simple check off
  counter, // quantitative target (e.g., 8 glasses, 20 pages)
  timer,   // duration based (e.g., 15 mins)
}

enum HabitCategory {
  all('All', Icons.grid_view_rounded),
  morning('Morning', Icons.wb_sunny_rounded),
  fitness('Fitness', Icons.fitness_center_rounded),
  mindfulness('Mindfulness', Icons.self_improvement_rounded),
  productivity('Productivity', Icons.bolt_rounded),
  health('Health', Icons.favorite_rounded);

  final String label;
  final IconData icon;
  const HabitCategory(this.label, this.icon);
}

enum BlockerCategory {
  energy(
    'Energy',
    Icons.bolt_rounded,
    Color(0xFFF59E0B),
    'Fatigued, low fuel, exhausted, or mentally drained',
  ),
  time(
    'Time',
    Icons.schedule_rounded,
    Color(0xFF3B82F6),
    'Packed schedule, urgent conflict, or ran out of hours',
  ),
  environment(
    'Environment',
    Icons.location_on_rounded,
    Color(0xFFA855F7),
    'Distracting room, wrong setting, noisy or unorganized space',
  ),
  motivation(
    'Motivation',
    Icons.psychology_rounded,
    Color(0xFFEC4899),
    'Mental friction, procrastination, anxiety, or low drive',
  );

  final String label;
  final IconData icon;
  final Color color;
  final String description;

  const BlockerCategory(this.label, this.icon, this.color, this.description);
}

class MicroReflection {
  final String id;
  final String habitId;
  final String habitTitle;
  final DateTime date;
  final TimeOfDay? scheduledTime;
  final BlockerCategory blocker;
  final String twoMinuteStep;
  final DateTime createdAt;
  final bool completedTwoMinuteStep;

  MicroReflection({
    required this.id,
    required this.habitId,
    required this.habitTitle,
    required this.date,
    this.scheduledTime,
    required this.blocker,
    required this.twoMinuteStep,
    DateTime? createdAt,
    this.completedTwoMinuteStep = false,
  }) : createdAt = createdAt ?? DateTime.now();

  MicroReflection copyWith({
    String? id,
    String? habitId,
    String? habitTitle,
    DateTime? date,
    TimeOfDay? scheduledTime,
    BlockerCategory? blocker,
    String? twoMinuteStep,
    DateTime? createdAt,
    bool? completedTwoMinuteStep,
  }) {
    return MicroReflection(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      habitTitle: habitTitle ?? this.habitTitle,
      date: date ?? this.date,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      blocker: blocker ?? this.blocker,
      twoMinuteStep: twoMinuteStep ?? this.twoMinuteStep,
      createdAt: createdAt ?? this.createdAt,
      completedTwoMinuteStep: completedTwoMinuteStep ?? this.completedTwoMinuteStep,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'habitTitle': habitTitle,
      'date': date.toIso8601String(),
      'scheduledHour': scheduledTime?.hour,
      'scheduledMinute': scheduledTime?.minute,
      'blocker': blocker.name,
      'twoMinuteStep': twoMinuteStep,
      'createdAt': createdAt.toIso8601String(),
      'completedTwoMinuteStep': completedTwoMinuteStep,
    };
  }

  factory MicroReflection.fromMap(Map<String, dynamic> map) {
    TimeOfDay? time;
    if (map['scheduledHour'] != null && map['scheduledMinute'] != null) {
      time = TimeOfDay(
        hour: map['scheduledHour'] as int,
        minute: map['scheduledMinute'] as int,
      );
    }
    BlockerCategory blockerCat;
    try {
      blockerCat = BlockerCategory.values.firstWhere(
        (b) => b.name == map['blocker'] || b.label == map['blocker'],
        orElse: () => BlockerCategory.energy,
      );
    } catch (_) {
      blockerCat = BlockerCategory.energy;
    }

    return MicroReflection(
      id: map['id']?.toString() ?? '',
      habitId: map['habitId']?.toString() ?? '',
      habitTitle: map['habitTitle']?.toString() ?? '',
      date: map['date'] != null ? DateTime.parse(map['date'].toString()) : DateTime.now(),
      scheduledTime: time,
      blocker: blockerCat,
      twoMinuteStep: map['twoMinuteStep']?.toString() ?? '',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt'].toString()) : DateTime.now(),
      completedTwoMinuteStep: map['completedTwoMinuteStep'] == true,
    );
  }
}

class Habit {
  final String id;
  String title;
  String subtitle;
  HabitCategory category;
  IconData icon;
  Color color;
  LinearGradient gradient;
  HabitType type;
  double currentProgress;
  double target;
  String unit;
  int streak;
  int bestStreak;
  List<DateTime> completedDates;
  List<MicroReflection> reflections;
  TimeOfDay? reminderTime;
  String frequency;
  String motivationalTip;

  Habit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.color,
    required this.gradient,
    required this.type,
    this.currentProgress = 0,
    required this.target,
    this.unit = '',
    this.streak = 0,
    this.bestStreak = 0,
    List<DateTime>? completedDates,
    List<MicroReflection>? reflections,
    this.reminderTime,
    this.frequency = 'Every day',
    this.motivationalTip = 'Small daily actions create massive results.',
  })  : completedDates = completedDates ?? [],
        reflections = reflections ?? [];

  bool get isCompleted => currentProgress >= target;

  double get progressRatio => target > 0 ? (currentProgress / target).clamp(0.0, 1.0) : 0.0;

  bool get isReflectedToday {
    final now = DateTime.now();
    return isSkippedOnDate(now);
  }

  void toggleCompletion() {
    final now = DateTime.now();
    if (isCompleted) {
      currentProgress = 0;
      completedDates.removeWhere((d) => _isSameDay(d, now));
      if (streak > 0) streak--;
    } else {
      // Clear any skip reflection for today if user completes it
      reflections.removeWhere((r) => _isSameDay(r.date, now));
      currentProgress = target;
      if (!completedDates.any((d) => _isSameDay(d, now))) {
        completedDates.add(now);
      }
      streak++;
      if (streak > bestStreak) bestStreak = streak;
    }
  }

  void markSkipped(MicroReflection reflection) {
    final now = DateTime.now();
    final targetDate = reflection.date;
    
    // Remove completion for that date
    completedDates.removeWhere((d) => _isSameDay(d, targetDate));
    if (_isSameDay(targetDate, now)) {
      currentProgress = 0;
    }

    // Replace or add reflection
    reflections.removeWhere((r) => _isSameDay(r.date, targetDate));
    reflections.add(reflection);
  }

  void clearDateStatus(DateTime date) {
    completedDates.removeWhere((d) => _isSameDay(d, date));
    reflections.removeWhere((r) => _isSameDay(r.date, date));
    final now = DateTime.now();
    if (_isSameDay(date, now)) {
      currentProgress = 0;
    }
  }

  void incrementProgress(double amount) {
    currentProgress = (currentProgress + amount).clamp(0.0, target * 1.5);
    final now = DateTime.now();
    if (isCompleted) {
      reflections.removeWhere((r) => _isSameDay(r.date, now));
      if (!completedDates.any((d) => _isSameDay(d, now))) {
        completedDates.add(now);
        streak++;
        if (streak > bestStreak) bestStreak = streak;
      }
    } else {
      completedDates.removeWhere((d) => _isSameDay(d, now));
    }
  }

  void decrementProgress(double amount) {
    currentProgress = (currentProgress - amount).clamp(0.0, target * 1.5);
    final now = DateTime.now();
    if (!isCompleted) {
      completedDates.removeWhere((d) => _isSameDay(d, now));
    }
  }

  bool isCompletedOnDate(DateTime date) {
    return completedDates.any((d) => _isSameDay(d, date));
  }

  bool isSkippedOnDate(DateTime date) {
    return reflections.any((r) => _isSameDay(r.date, date));
  }

  MicroReflection? getReflectionOnDate(DateTime date) {
    try {
      return reflections.firstWhere((r) => _isSameDay(r.date, date));
    } catch (_) {
      return null;
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Habit copyWith({
    String? id,
    String? title,
    String? subtitle,
    HabitCategory? category,
    IconData? icon,
    Color? color,
    LinearGradient? gradient,
    HabitType? type,
    double? currentProgress,
    double? target,
    String? unit,
    int? streak,
    int? bestStreak,
    List<DateTime>? completedDates,
    List<MicroReflection>? reflections,
    TimeOfDay? reminderTime,
    String? frequency,
    String? motivationalTip,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
      type: type ?? this.type,
      currentProgress: currentProgress ?? this.currentProgress,
      target: target ?? this.target,
      unit: unit ?? this.unit,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      completedDates: completedDates ?? List.from(this.completedDates),
      reflections: reflections ?? List.from(this.reflections),
      reminderTime: reminderTime ?? this.reminderTime,
      frequency: frequency ?? this.frequency,
      motivationalTip: motivationalTip ?? this.motivationalTip,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'category': category.name,
      'iconCodePoint': icon.codePoint,
      'iconFontFamily': icon.fontFamily,
      'iconFontPackage': icon.fontPackage,
      'colorValue': color.value,
      'gradientColors': gradient.colors.map((c) => c.value).toList(),
      'type': type.name,
      'currentProgress': currentProgress,
      'target': target,
      'unit': unit,
      'streak': streak,
      'bestStreak': bestStreak,
      'completedDates': completedDates.map((d) => d.toIso8601String()).toList(),
      'reflections': reflections.map((r) => r.toMap()).toList(),
      'reminderHour': reminderTime?.hour,
      'reminderMinute': reminderTime?.minute,
      'frequency': frequency,
      'motivationalTip': motivationalTip,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    HabitCategory cat;
    try {
      cat = HabitCategory.values.firstWhere(
        (c) => c.name == map['category'] || c.label == map['category'],
        orElse: () => HabitCategory.health,
      );
    } catch (_) {
      cat = HabitCategory.health;
    }

    HabitType habitType;
    try {
      habitType = HabitType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => HabitType.boolean,
      );
    } catch (_) {
      habitType = HabitType.boolean;
    }

    final codePoint = map['iconCodePoint'] as int? ?? Icons.check_circle_outline_rounded.codePoint;
    final fontFamily = map['iconFontFamily'] as String? ?? (codePoint == Icons.check_circle_outline_rounded.codePoint ? Icons.check_circle_outline_rounded.fontFamily : 'MaterialIcons');
    final fontPackage = map['iconFontPackage'] as String?;
    final iconData = IconData(codePoint, fontFamily: fontFamily, fontPackage: fontPackage);

    final colorVal = map['colorValue'] as int? ?? AppColors.primary.value;
    final color = Color(colorVal);

    LinearGradient grad;
    if (map['gradientColors'] != null && (map['gradientColors'] as List).isNotEmpty) {
      final colors = (map['gradientColors'] as List).map((c) => Color(c as int)).toList();
      grad = LinearGradient(colors: colors);
    } else {
      grad = AppColors.primaryGradient;
    }

    TimeOfDay? reminder;
    if (map['reminderHour'] != null && map['reminderMinute'] != null) {
      reminder = TimeOfDay(
        hour: map['reminderHour'] as int,
        minute: map['reminderMinute'] as int,
      );
    }

    List<DateTime> dates = [];
    if (map['completedDates'] != null) {
      dates = (map['completedDates'] as List)
          .map((d) => DateTime.tryParse(d.toString()))
          .whereType<DateTime>()
          .toList();
    }

    List<MicroReflection> refs = [];
    if (map['reflections'] != null) {
      refs = (map['reflections'] as List)
          .map((r) => MicroReflection.fromMap(Map<String, dynamic>.from(r as Map)))
          .toList();
    }

    return Habit(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      subtitle: map['subtitle']?.toString() ?? '',
      category: cat,
      icon: iconData,
      color: color,
      gradient: grad,
      type: habitType,
      currentProgress: (map['currentProgress'] as num?)?.toDouble() ?? 0.0,
      target: (map['target'] as num?)?.toDouble() ?? 1.0,
      unit: map['unit']?.toString() ?? '',
      streak: map['streak'] as int? ?? 0,
      bestStreak: map['bestStreak'] as int? ?? 0,
      completedDates: dates,
      reflections: refs,
      reminderTime: reminder,
      frequency: map['frequency']?.toString() ?? 'Every day',
      motivationalTip: map['motivationalTip']?.toString() ?? 'Small daily actions create massive results.',
    );
  }

  // Pre-configured Sample Dataset with inspiring, realistic habits and reflection intelligence
  static List<Habit> get sampleHabits {
    final today = DateTime.now();
    final pastDays = List.generate(
      28,
      (i) => DateTime(today.year, today.month, today.day).subtract(Duration(days: i + 1)),
    );

    return [
      Habit(
        id: '1',
        title: 'Drink 3L Water',
        subtitle: 'Optimal hydration & mental clarity',
        category: HabitCategory.health,
        icon: Icons.water_drop_rounded,
        color: AppColors.water,
        gradient: AppColors.cyanGradient,
        type: HabitType.counter,
        currentProgress: 2.25,
        target: 3.0,
        unit: 'L',
        streak: 12,
        bestStreak: 18,
        completedDates: [pastDays[0], pastDays[1], pastDays[2], pastDays[3], pastDays[4], pastDays[6], pastDays[7]],
        reflections: [
          MicroReflection(
            id: 'r_w1',
            habitId: '1',
            habitTitle: 'Drink 3L Water',
            date: pastDays[5],
            scheduledTime: const TimeOfDay(hour: 9, minute: 0),
            blocker: BlockerCategory.environment,
            twoMinuteStep: 'Filled my 1L stainless bottle to keep directly on work desk.',
            completedTwoMinuteStep: true,
          ),
        ],
        reminderTime: const TimeOfDay(hour: 9, minute: 0),
        frequency: 'Every day',
        motivationalTip: 'Hydration boosts cognitive energy by up to 20%!',
      ),
      Habit(
        id: '2',
        title: 'Morning Meditation',
        subtitle: '15 mins mindfulness & breathwork',
        category: HabitCategory.mindfulness,
        icon: Icons.self_improvement_rounded,
        color: AppColors.mindfulness,
        gradient: AppColors.purpleGradient,
        type: HabitType.timer,
        currentProgress: 15,
        target: 15,
        unit: 'mins',
        streak: 8,
        bestStreak: 14,
        completedDates: [today, pastDays[0], pastDays[1], pastDays[2], pastDays[4], pastDays[5]],
        reflections: [
          // 4 reflections at 9 PM (21:00) due to Energy depletion - directly generating the user's prompt diagnostic
          MicroReflection(
            id: 'r_m1',
            habitId: '2',
            habitTitle: 'Morning Meditation',
            date: pastDays[3],
            scheduledTime: const TimeOfDay(hour: 21, minute: 0),
            blocker: BlockerCategory.energy,
            twoMinuteStep: 'Did 3 slow, deep abdominal breaths lying on bed.',
            completedTwoMinuteStep: true,
          ),
          MicroReflection(
            id: 'r_m2',
            habitId: '2',
            habitTitle: 'Morning Meditation',
            date: pastDays[7],
            scheduledTime: const TimeOfDay(hour: 21, minute: 0),
            blocker: BlockerCategory.energy,
            twoMinuteStep: 'Did a 2-minute progressive shoulder relaxation.',
            completedTwoMinuteStep: true,
          ),
          MicroReflection(
            id: 'r_m3',
            habitId: '2',
            habitTitle: 'Morning Meditation',
            date: pastDays[11],
            scheduledTime: const TimeOfDay(hour: 21, minute: 0),
            blocker: BlockerCategory.energy,
            twoMinuteStep: 'Closed eyes for 60 seconds of gratitude before sleep.',
            completedTwoMinuteStep: true,
          ),
          MicroReflection(
            id: 'r_m4',
            habitId: '2',
            habitTitle: 'Morning Meditation',
            date: pastDays[15],
            scheduledTime: const TimeOfDay(hour: 21, minute: 0),
            blocker: BlockerCategory.energy,
            twoMinuteStep: 'Listened to 2 minutes of calming rain sounds.',
            completedTwoMinuteStep: true,
          ),
        ],
        reminderTime: const TimeOfDay(hour: 7, minute: 30),
        frequency: 'Weekdays',
        motivationalTip: 'A calm mind is your ultimate superpower.',
      ),
      Habit(
        id: '3',
        title: 'Read Atomic Habits',
        subtitle: '20 pages daily chapter goal',
        category: HabitCategory.productivity,
        icon: Icons.menu_book_rounded,
        color: AppColors.primary,
        gradient: AppColors.primaryGradient,
        type: HabitType.counter,
        currentProgress: 14,
        target: 20,
        unit: 'pages',
        streak: 21,
        bestStreak: 25,
        completedDates: [pastDays[0], pastDays[1], pastDays[2], pastDays[3]],
        reflections: [
          MicroReflection(
            id: 'r_r1',
            habitId: '3',
            habitTitle: 'Read Atomic Habits',
            date: pastDays[4],
            scheduledTime: const TimeOfDay(hour: 21, minute: 30),
            blocker: BlockerCategory.motivation,
            twoMinuteStep: 'Read just 1 paragraph and highlighted key takeaways.',
            completedTwoMinuteStep: true,
          ),
        ],
        reminderTime: const TimeOfDay(hour: 21, minute: 30),
        frequency: 'Every day',
        motivationalTip: 'Reading 20 pages a day is over 30 books a year.',
      ),
      Habit(
        id: '4',
        title: 'Full Body HIIT / Workout',
        subtitle: '45 mins strength & cardio',
        category: HabitCategory.fitness,
        icon: Icons.fitness_center_rounded,
        color: AppColors.fitness,
        gradient: AppColors.roseGradient,
        type: HabitType.boolean,
        currentProgress: 1.0,
        target: 1.0,
        unit: 'session',
        streak: 5,
        bestStreak: 12,
        completedDates: [today, pastDays[0], pastDays[2], pastDays[3]],
        reflections: [
          MicroReflection(
            id: 'r_h1',
            habitId: '4',
            habitTitle: 'Full Body HIIT / Workout',
            date: pastDays[1],
            scheduledTime: const TimeOfDay(hour: 18, minute: 0),
            blocker: BlockerCategory.time,
            twoMinuteStep: 'Did 10 air squats and 10 jumping jacks in work clothes.',
            completedTwoMinuteStep: true,
          ),
          MicroReflection(
            id: 'r_h2',
            habitId: '4',
            habitTitle: 'Full Body HIIT / Workout',
            date: pastDays[6],
            scheduledTime: const TimeOfDay(hour: 18, minute: 0),
            blocker: BlockerCategory.time,
            twoMinuteStep: 'Held a 60-second plank next to my chair.',
            completedTwoMinuteStep: true,
          ),
        ],
        reminderTime: const TimeOfDay(hour: 18, minute: 0),
        frequency: 'Mon, Wed, Fri, Sat',
        motivationalTip: 'Sweat now, shine later. You are building resilience.',
      ),
      Habit(
        id: '5',
        title: 'No Sugar & Clean Diet',
        subtitle: 'Zero processed sugar & junk snacks',
        category: HabitCategory.health,
        icon: Icons.eco_rounded,
        color: AppColors.success,
        gradient: AppColors.emeraldGradient,
        type: HabitType.boolean,
        currentProgress: 1.0,
        target: 1.0,
        unit: 'day',
        streak: 15,
        bestStreak: 30,
        completedDates: [today, pastDays[0], pastDays[1], pastDays[2], pastDays[3], pastDays[4]],
        reflections: [],
        reminderTime: null,
        frequency: 'Every day',
        motivationalTip: 'Your body is your temple. Fuel it with vitality.',
      ),
      Habit(
        id: '6',
        title: 'Deep Work Session',
        subtitle: '2 hours uninterrupted focused coding',
        category: HabitCategory.productivity,
        icon: Icons.laptop_chromebook_rounded,
        color: AppColors.flameAmber,
        gradient: AppColors.amberGradient,
        type: HabitType.timer,
        currentProgress: 60,
        target: 120,
        unit: 'mins',
        streak: 9,
        bestStreak: 16,
        completedDates: [pastDays[0], pastDays[1]],
        reflections: [
          MicroReflection(
            id: 'r_d1',
            habitId: '6',
            habitTitle: 'Deep Work Session',
            date: pastDays[2],
            scheduledTime: const TimeOfDay(hour: 10, minute: 0),
            blocker: BlockerCategory.environment,
            twoMinuteStep: 'Wrote down the 3 top priorities on a physical notepad.',
            completedTwoMinuteStep: true,
          ),
        ],
        reminderTime: const TimeOfDay(hour: 10, minute: 0),
        frequency: 'Weekdays',
        motivationalTip: 'Deep focus turns effort into mastery.',
      ),
      Habit(
        id: '7',
        title: 'Gratitude & Evening Journal',
        subtitle: '3 things I am thankful for today',
        category: HabitCategory.morning,
        icon: Icons.auto_stories_rounded,
        color: AppColors.accentPink,
        gradient: const LinearGradient(
          colors: [Color(0xFFDB2777), Color(0xFFF472B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        type: HabitType.boolean,
        currentProgress: 0,
        target: 1.0,
        unit: 'entry',
        streak: 4,
        bestStreak: 10,
        completedDates: [pastDays[0], pastDays[1]],
        reflections: [],
        reminderTime: const TimeOfDay(hour: 22, minute: 0),
        frequency: 'Every day',
        motivationalTip: 'Gratitude turns what we have into enough.',
      ),
    ];
  }
}

