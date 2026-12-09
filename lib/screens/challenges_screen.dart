import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class ChallengesScreen extends StatelessWidget {
  final List<Habit> habits;

  const ChallengesScreen({
    super.key,
    this.habits = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 1. 30-Day Hydration Hero Progress
    final waterHabits = habits.where((h) => h.category == HabitCategory.health || h.title.toLowerCase().contains('water')).toList();
    final hydrationDays = waterHabits.fold<Set<String>>({}, (set, h) {
      for (var d in h.completedDates) {
        set.add('${d.year}_${d.month}_${d.day}');
      }
      if (h.isCompleted) {
        final now = DateTime.now();
        set.add('${now.year}_${now.month}_${now.day}');
      }
      return set;
    }).length;

    // 2. 14-Day Unbroken Streak Progress
    final maxStreak = habits.fold<int>(0, (max, h) => h.streak > max ? h.streak : max);

    // 3. 7-Day Mindful Silence Progress
    final mindHabits = habits.where((h) => h.category == HabitCategory.mindfulness).toList();
    final mindDays = mindHabits.fold<Set<String>>({}, (set, h) {
      for (var d in h.completedDates) {
        set.add('${d.year}_${d.month}_${d.day}');
      }
      if (h.isCompleted) {
        final now = DateTime.now();
        set.add('${now.year}_${now.month}_${now.day}');
      }
      return set;
    }).length;

    // 4. 21-Day Atomic Reader Club Progress
    final prodHabits = habits.where((h) => h.category == HabitCategory.productivity).toList();
    final prodDays = prodHabits.fold<Set<String>>({}, (set, h) {
      for (var d in h.completedDates) {
        set.add('${d.year}_${d.month}_${d.day}');
      }
      if (h.isCompleted) {
        final now = DateTime.now();
        set.add('${now.year}_${now.month}_${now.day}');
      }
      return set;
    }).length;

    final activeChallenges = [
      {
        'title': '30-Day Hydration Hero',
        'desc': 'Drink at least 2.5L of water every single day',
        'progress': hydrationDays.clamp(0, 30),
        'target': 30,
        'daysLeft': '${30 - hydrationDays.clamp(0, 30)} days left',
        'icon': Icons.water_drop_rounded,
        'color': AppColors.water,
        'gradient': AppColors.cyanGradient,
        'xp': '+500 XP',
        'badge': 'Hydro Master',
      },
      {
        'title': '14-Day Unbroken Streak',
        'desc': 'Complete all daily habits without missing any day',
        'progress': maxStreak.clamp(0, 14),
        'target': 14,
        'daysLeft': '${14 - maxStreak.clamp(0, 14)} days left',
        'icon': Icons.local_fire_department_rounded,
        'color': AppColors.flame,
        'gradient': AppColors.flameGradient,
        'xp': '+350 XP',
        'badge': 'Flame Lord',
      },
      {
        'title': '7-Day Mindful Silence',
        'desc': 'Meditate for at least 15 mins each morning',
        'progress': mindDays.clamp(0, 7),
        'target': 7,
        'daysLeft': '${7 - mindDays.clamp(0, 7)} days left',
        'icon': Icons.self_improvement_rounded,
        'color': AppColors.mindfulness,
        'gradient': AppColors.purpleGradient,
        'xp': '+250 XP',
        'badge': 'Zen Monk',
      },
      {
        'title': 'Atomic Reader Club',
        'desc': 'Read 20+ pages for 21 consecutive days',
        'progress': prodDays.clamp(0, 21),
        'target': 21,
        'daysLeft': '${21 - prodDays.clamp(0, 21)} days left',
        'icon': Icons.menu_book_rounded,
        'color': AppColors.primary,
        'gradient': AppColors.primaryGradient,
        'xp': '+400 XP',
        'badge': 'Bookworm',
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          'Habit Challenges 🏆',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 22),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner for Season Challenge
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB45309), Color(0xFFF59E0B), Color(0xFFFCD34D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'SPECIAL SEASON EVENT',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Summer Habit Sprint 🔥',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Complete 50 habit logs this month to unlock the Grandmaster Obsidian Trophy!',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 36),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Active Challenges Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Active Challenges',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                Text(
                  '${activeChallenges.length} in progress',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // List of challenges
            ...activeChallenges.map((item) {
              final progress = item['progress'] as int;
              final target = item['target'] as int;
              final ratio = (progress / target).clamp(0.0, 1.0);
              final color = item['color'] as Color;
              final gradient = item['gradient'] as LinearGradient;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: gradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(item['icon'] as IconData, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['desc'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 8,
                        child: LinearProgressIndicator(
                          value: ratio,
                          backgroundColor: isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Bottom info row: Progress count + Days left + XP Reward
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$progress of $target days (${daysLeftText(ratio)})',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.flameAmber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.stars_rounded, color: AppColors.flameAmber, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    item['xp'] as String,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.flameAmber,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String daysLeftText(double ratio) {
    return '${(ratio * 100).toInt()}%';
  }
}
