import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class WeeklyCalendarStrip extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onSelectDate;
  final List<Habit> habits;

  const WeeklyCalendarStrip({
    super.key,
    required this.selectedDate,
    required this.onSelectDate,
    required this.habits,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Calculate current week starting from Monday
    final currentWeekDay = today.weekday; // 1 = Monday, 7 = Sunday
    final startOfWeek = today.subtract(Duration(days: currentWeekDay - 1));

    final weekDays = List.generate(7, (index) {
      return startOfWeek.add(Duration(days: index));
    });

    final monthFormat = DateFormat('MMMM yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header: Month + "Today" quick button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  monthFormat.format(selectedDate),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
            if (!_isSameDay(selectedDate, today))
              InkWell(
                onTap: () => onSelectDate(today),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Jump to Today',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal 7-day strip
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: weekDays.map((date) {
            final isSelected = _isSameDay(date, selectedDate);
            final isTodayDate = _isSameDay(date, today);
            final isPastOrToday = date.isBefore(today) || isTodayDate;

            // Check completion and reflection status for this day
            int completedForDay = 0;
            int reflectedForDay = 0;
            if (isPastOrToday && habits.isNotEmpty) {
              completedForDay = habits.where((h) => h.isCompletedOnDate(date)).length;
              reflectedForDay = habits.where((h) => h.isSkippedOnDate(date)).length;
            }
            final double dayRatio = habits.isNotEmpty ? (completedForDay / habits.length) : 0.0;
            final bool hasReflection = reflectedForDay > 0;

            return Expanded(
              child: GestureDetector(
                onTap: () => onSelectDate(date),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    color: isSelected
                        ? null
                        : (isTodayDate
                            ? (isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.lightSurfaceElevated)
                            : (isDark ? AppColors.darkSurface : AppColors.lightSurface)),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : (isTodayDate
                              ? AppColors.primary.withOpacity(0.5)
                              : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder)),
                      width: isTodayDate && !isSelected ? 1.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    children: [
                      // Day Name (e.g. "Mon")
                      Text(
                        DateFormat('E').format(date).substring(0, 3).toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white.withOpacity(0.9)
                              : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Day Number (e.g. "24")
                      Text(
                        DateFormat('d').format(date),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Completion / Reflection Indicator Dot
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? Colors.white
                              : (dayRatio == 1.0 && isPastOrToday
                                  ? AppColors.success
                                  : (dayRatio > 0 && isPastOrToday
                                      ? AppColors.primaryLight
                                      : (hasReflection && isPastOrToday
                                          ? const Color(0xFFF59E0B)
                                          : (isDark
                                              ? Colors.white.withOpacity(0.1)
                                              : Colors.black.withOpacity(0.1))))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
