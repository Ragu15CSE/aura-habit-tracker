import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfile user;
  final List<Habit> habits;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback? onLogOut;

  const ProfileScreen({
    super.key,
    required this.user,
    this.habits = const [],
    required this.isDarkMode,
    required this.onToggleTheme,
    this.onLogOut,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _hapticFeedback = true;

  void _confirmLogOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Sign Out of Aura?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'You will return to the login screen. Your local habit data and progress will be safely preserved.',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (widget.onLogOut != null) {
                widget.onLogOut!();
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.fitness),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final habits = widget.habits;

    final maxStreak = habits.fold<int>(0, (max, h) => h.streak > max ? h.streak : max);
    final totalCheckins = habits.fold<int>(0, (sum, h) => sum + h.completedDates.length + (h.isCompleted ? 1 : 0));
    final displayXP = user.xp + (totalCheckins * 25);
    final calculatedLevel = (displayXP / 300).floor() + 1;
    final currentLevelXP = displayXP % 300;
    const levelTargetXP = 300;

    // Water completions
    final waterCompletions = habits.where((h) => h.category == HabitCategory.health || h.title.toLowerCase().contains('water'))
        .fold<int>(0, (s, h) => s + h.completedDates.length + (h.isCompleted ? 1 : 0));
    // Mindfulness completions
    final zenCompletions = habits.where((h) => h.category == HabitCategory.mindfulness)
        .fold<int>(0, (s, h) => s + h.completedDates.length + (h.isCompleted ? 1 : 0));
    // Morning completions
    final morningCompletions = habits.where((h) => h.category == HabitCategory.morning)
        .fold<int>(0, (s, h) => s + h.completedDates.length + (h.isCompleted ? 1 : 0));

    final badges = [
      {'title': '14-Day Streak', 'icon': Icons.local_fire_department_rounded, 'color': AppColors.flame, 'unlocked': maxStreak >= 14},
      {'title': 'Hydration King', 'icon': Icons.water_drop_rounded, 'color': AppColors.water, 'unlocked': waterCompletions >= 7},
      {'title': 'Early Bird', 'icon': Icons.wb_sunny_rounded, 'color': AppColors.flameAmber, 'unlocked': morningCompletions >= 5},
      {'title': 'Zen Master', 'icon': Icons.self_improvement_rounded, 'color': AppColors.mindfulness, 'unlocked': zenCompletions >= 7},
      {'title': 'Iron Will', 'icon': Icons.fitness_center_rounded, 'color': AppColors.fitness, 'unlocked': totalCheckins >= 20},
      {'title': 'Obsidian Club', 'icon': Icons.military_tech_rounded, 'color': AppColors.primary, 'unlocked': displayXP >= 2000},
    ];

    final levelTitle = calculatedLevel >= 5 ? 'Habit Master 🌟' : (calculatedLevel >= 2 ? 'Habit Builder ⚡' : 'Habit Explorer 🌱');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          'My Profile',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 22),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Avatar Card with Level & XP
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Avatar with gradient border
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: CircleAvatar(
                          radius: 34,
                          backgroundColor: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                          child: Text(
                            user.avatar.isNotEmpty ? user.avatar : '⚡',
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Level $calculatedLevel • $levelTitle',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Daily Mantra / Bio
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.format_quote_rounded, color: AppColors.flameAmber, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '"${user.bioOrMantra}"',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Level XP progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Level $calculatedLevel Progress',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$currentLevelXP / $levelTargetXP XP',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 8,
                      child: LinearProgressIndicator(
                        value: (currentLevelXP / levelTargetXP).clamp(0.0, 1.0),
                        backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Lifestyle Rhythm & Focus Pillars Row
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.alarm_rounded, color: AppColors.flameAmber, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Rhythm Style',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user.routineStyle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.track_changes_rounded, color: AppColors.success, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Daily Target',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${user.dailyCommitment} Habits / Day',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Badges & Achievements
            Text(
              'Earned Badges',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 14),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemCount: badges.length,
              itemBuilder: (context, index) {
                final b = badges[index];
                final unlocked = b['unlocked'] as bool;
                final color = b['color'] as Color;

                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: unlocked
                          ? color.withOpacity(0.3)
                          : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: unlocked ? color.withOpacity(0.18) : Colors.grey.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          b['icon'] as IconData,
                          color: unlocked ? color : Colors.grey,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        b['title'] as String,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: unlocked
                              ? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                              : Colors.grey,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 28),

            // Settings & Preferences
            Text(
              'App Settings',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 14),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      'Dark Mode',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Switch between dark & light styling',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12),
                    ),
                    secondary: Icon(
                      widget.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: AppColors.primary,
                    ),
                    value: widget.isDarkMode,
                    onChanged: (val) => widget.onToggleTheme(),
                  ),
                  const Divider(height: 1, indent: 60),
                  SwitchListTile(
                    title: Text(
                      'Daily Reminders',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Receive habit reminders on scheduled time',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12),
                    ),
                    secondary: const Icon(Icons.notifications_active_rounded, color: AppColors.water),
                    value: _notificationsEnabled,
                    onChanged: (val) => setState(() => _notificationsEnabled = val),
                  ),
                  const Divider(height: 1, indent: 60),
                  SwitchListTile(
                    title: Text(
                      'Haptic Feedback',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Vibrate when checking off habits',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12),
                    ),
                    secondary: const Icon(Icons.vibration_rounded, color: AppColors.mindfulness),
                    value: _hapticFeedback,
                    onChanged: (val) => setState(() => _hapticFeedback = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Sign Out / Switch Account Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _confirmLogOut,
                icon: const Icon(Icons.logout_rounded, color: AppColors.fitness, size: 18),
                label: Text(
                  'Sign Out / Switch Account',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.fitness,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: AppColors.fitness.withOpacity(0.4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
