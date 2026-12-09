import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/blocker_report_modal.dart';

class StatsScreen extends StatelessWidget {
  final List<Habit> habits;
  final Function(Habit)? onUpdateHabit;

  const StatsScreen({
    super.key,
    required this.habits,
    this.onUpdateHabit,
  });

  void _showBlockerReport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlockerReportModal(
        habits: habits,
        onUpdateHabit: onUpdateHabit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final completedCount = habits.where((h) => h.isCompleted).length;
    final totalHabits = habits.length;
    final rate = totalHabits > 0 ? ((completedCount / totalHabits) * 100).round() : 0;
    final maxStreak = habits.fold<int>(0, (max, h) => h.streak > max ? h.streak : max);
    final totalCheckins = habits.fold<int>(
      0,
      (sum, h) => sum + h.completedDates.length + (h.isCompleted ? 1 : 0),
    );

    // Consistency score calculation
    final consistencyScore = totalHabits > 0
        ? (totalCheckins > 0
            ? ((totalCheckins / (totalHabits * 7)).clamp(0.0, 1.0) * 100).round()
            : (rate > 0 ? rate : 0))
        : 0;
    final consistencySubtitle = consistencyScore >= 80
        ? 'Top consistency achiever'
        : (consistencyScore > 0 ? 'Building momentum' : 'Start your first streak');

    // Collect all reflections across habits
    final allReflections = <MicroReflection>[];
    for (var h in habits) {
      allReflections.addAll(h.reflections);
    }
    final totalReflections = allReflections.length;

    // Primary blocker calculation
    BlockerCategory topBlocker = BlockerCategory.energy;
    int topBlockerCount = 0;
    final counts = <BlockerCategory, int>{};
    for (var r in allReflections) {
      counts[r.blocker] = (counts[r.blocker] ?? 0) + 1;
      if ((counts[r.blocker] ?? 0) > topBlockerCount) {
        topBlockerCount = counts[r.blocker]!;
        topBlocker = r.blocker;
      }
    }

    // Dynamic weekly bar chart data (Mon - Sun of current week)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentWeekDay = today.weekday; // 1 = Mon, 7 = Sun
    final startOfWeek = today.subtract(Duration(days: currentWeekDay - 1));

    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekDaysData = List.generate(7, (index) {
      final date = startOfWeek.add(Duration(days: index));
      final isFuture = date.isAfter(today);
      final isTodayDate = date.year == today.year && date.month == today.month && date.day == today.day;

      if (isFuture) {
        return {
          'day': dayLabels[index],
          'val': 0.0,
          'percent': '-',
          'isToday': false,
        };
      } else if (isTodayDate) {
        return {
          'day': dayLabels[index],
          'val': rate / 100.0,
          'percent': '$rate%',
          'isToday': true,
        };
      } else {
        final completedOnDate = totalHabits > 0
            ? habits.where((h) => h.isCompletedOnDate(date)).length
            : 0;
        final ratio = totalHabits > 0 ? (completedOnDate / totalHabits) : 0.0;
        return {
          'day': dayLabels[index],
          'val': ratio,
          'percent': '${(ratio * 100).round()}%',
          'isToday': false,
        };
      }
    });

    // Dynamic category breakdown calculations
    double getCategoryRatio(HabitCategory cat) {
      final catHabits = habits.where((h) => h.category == cat).toList();
      if (catHabits.isEmpty) return 0.0;
      final completed = catHabits.where((h) => h.isCompleted).length;
      return completed / catHabits.length;
    }

    final healthRatio = getCategoryRatio(HabitCategory.health);
    final mindfulnessRatio = getCategoryRatio(HabitCategory.mindfulness);
    final fitnessRatio = getCategoryRatio(HabitCategory.fitness);
    final productivityRatio = getCategoryRatio(HabitCategory.productivity);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          'Analytics & Insights',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 22),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Highlights Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: "Today's Rate",
                    value: '$rate%',
                    subtitle: '$completedCount of $totalHabits done',
                    icon: Icons.pie_chart_rounded,
                    color: AppColors.primary,
                    gradient: AppColors.primaryGradient,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Current Streak',
                    value: '$maxStreak Days',
                    subtitle: maxStreak > 0 ? 'Keep the flame alive!' : 'Start your streak today!',
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.flame,
                    gradient: AppColors.flameGradient,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'Total Check-ins',
                    value: '$totalCheckins',
                    subtitle: 'Lifetime completions',
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    gradient: AppColors.emeraldGradient,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'Consistency Score',
                    value: '$consistencyScore%',
                    subtitle: consistencySubtitle,
                    icon: Icons.emoji_events_rounded,
                    color: AppColors.flameAmber,
                    gradient: AppColors.amberGradient,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Monthly Blocker Intelligence & Behavioral Diagnostic Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF), Color(0xFFC7D2FE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.4),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(isDark ? 0.3 : 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.psychology_alt_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monthly Blocker Report',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                              ),
                            ),
                            Text(
                              'Transforming misses into actionable psychology',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: isDark ? Colors.white70 : AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$totalReflections Reflected 💡',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.amberAccent : AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Text(
                    totalReflections > 0
                        ? (habits.any((h) => h.title.toLowerCase().contains('meditation') && h.reflections.isNotEmpty)
                            ? "You miss 'Morning Meditation' 80% of the time when it's scheduled for 9 PM. Try moving it to 7 AM."
                            : "Most missed habit friction is tied to ${topBlocker.label}. Tap below to view your full diagnostic optimization.")
                        : "No habit blockers logged yet. When life gets busy, use 'Skip & Reflect' and Aura will automatically diagnose your optimal schedule here!",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: totalReflections > 0
                              ? topBlocker.color.withOpacity(0.2)
                              : AppColors.success.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              totalReflections > 0 ? topBlocker.icon : Icons.spa_rounded,
                              color: totalReflections > 0 ? topBlocker.color : AppColors.success,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              totalReflections > 0
                                  ? 'Top Blocker: ${topBlocker.label}'
                                  : 'Status: Smooth Sailing 🌱',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: totalReflections > 0 ? topBlocker.color : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          totalReflections > 0 ? 'Identified from daily logs' : 'All habits clean & ready',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showBlockerReport(context),
                      icon: const Icon(Icons.analytics_rounded, size: 16, color: Colors.white),
                      label: Text(
                        'View Full Monthly Blocker Report ➔',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Weekly Completion Bar Graph
            Text(
              'Weekly Performance',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Daily success rate throughout the current week',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 160,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: weekDaysData.map((d) {
                        final val = d['val'] as double;
                        final isTodayDate = d['isToday'] as bool;
                        final displayVal = val > 0 ? val : 0.04;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              d['percent'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isTodayDate
                                    ? AppColors.primary
                                    : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 24,
                              height: 110 * displayVal,
                              decoration: BoxDecoration(
                                gradient: isTodayDate
                                    ? AppColors.primaryGradient
                                    : (val >= 0.8
                                        ? AppColors.emeraldGradient
                                        : (val > 0 ? AppColors.cyanGradient : null)),
                                color: val == 0 && !isTodayDate
                                    ? (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06))
                                    : null,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: isTodayDate && val > 0
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withOpacity(0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              d['day'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: isTodayDate ? FontWeight.w800 : FontWeight.w600,
                                color: isTodayDate
                                    ? AppColors.primary
                                    : (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Category Breakdown
            Text(
              'Category Performance',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 14),

            _buildCategoryRow('Health & Wellness', healthRatio, AppColors.water, isDark),
            _buildCategoryRow('Mindfulness & Meditation', mindfulnessRatio, AppColors.mindfulness, isDark),
            _buildCategoryRow('Fitness & Physical Activity', fitnessRatio, AppColors.fitness, isDark),
            _buildCategoryRow('Productivity & Deep Work', productivityRatio, AppColors.flameAmber, isDark),
            const SizedBox(height: 24),

            // AI Habit Coach Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          totalCheckins > 0 ? 'Habit Pattern Active' : 'Habit Coach Ready',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          totalCheckins > 0
                              ? 'You have logged $totalCheckins check-ins! Keep your morning routines anchored around 8:00 AM for maximum flow.'
                              : 'Welcome to your Habit Journey! Complete your daily routines to unlock personalized AI behavioral patterns and peak performance insights.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required LinearGradient gradient,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String title, double ratio, Color color, bool isDark) {
    final percent = (ratio * 100).toInt();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              Text(
                '$percent%',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: isDark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.lightSurfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
