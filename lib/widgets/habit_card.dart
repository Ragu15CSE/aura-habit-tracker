import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitCard extends StatefulWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final Function(double) onIncrement;
  final Function(double) onDecrement;
  final VoidCallback onTapDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onSkipWithReflection;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    required this.onIncrement,
    required this.onDecrement,
    required this.onTapDetails,
    this.onEdit,
    this.onSkipWithReflection,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _handleTapToggle() {
    _bounceController.forward().then((_) {
      _bounceController.reverse();
    });
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final habit = widget.habit;
    final isCompleted = habit.isCompleted;
    final isReflectedToday = habit.isReflectedToday;
    final todayReflection = habit.getReflectionOnDate(DateTime.now());

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isCompleted
                ? habit.color.withOpacity(0.35)
                : (isReflectedToday
                    ? const Color(0xFFF59E0B).withOpacity(0.4)
                    : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder)),
            width: isCompleted || isReflectedToday ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted
                  ? habit.color.withOpacity(isDark ? 0.15 : 0.08)
                  : (isReflectedToday
                      ? const Color(0xFFF59E0B).withOpacity(isDark ? 0.12 : 0.06)
                      : Colors.black.withOpacity(isDark ? 0.2 : 0.04)),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: widget.onTapDetails,
            onLongPress: widget.onEdit,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Main Row
                  Row(
                    children: [
                      // Icon with Gradient container
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: habit.gradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: habit.color.withOpacity(0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          habit.icon,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Habit Title, Subtitle, and Badges
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    habit.title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                                      decorationColor: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted,
                                      color: isCompleted
                                          ? (isDark
                                              ? AppColors.darkTextMuted
                                              : AppColors.lightTextMuted)
                                          : (isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.lightTextPrimary),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isReflectedToday && todayReflection != null) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                    decoration: BoxDecoration(
                                      color: todayReflection.blocker.color.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: todayReflection.blocker.color.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          todayReflection.blocker.icon,
                                          color: todayReflection.blocker.color,
                                          size: 11,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          'Reflected 💡',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: todayReflection.blocker.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                if (habit.streak > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF5722).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.local_fire_department_rounded,
                                          color: Color(0xFFFF5722),
                                          size: 13,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${habit.streak}d',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFFFF5722),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isReflectedToday && todayReflection != null
                                  ? '2-Min Step: "${todayReflection.twoMinuteStep}"'
                                  : habit.subtitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: isReflectedToday
                                    ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706))
                                    : (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary),
                                fontStyle: isReflectedToday ? FontStyle.italic : FontStyle.normal,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Action Buttons (Reflect Button + Complete Button)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.onSkipWithReflection != null) ...[
                            IconButton(
                              onPressed: widget.onSkipWithReflection,
                              tooltip: isReflectedToday ? 'View/Edit Micro-Reflection' : 'Skip & Reflect',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                              icon: Icon(
                                isReflectedToday ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded,
                                size: 20,
                                color: isReflectedToday
                                    ? const Color(0xFFF59E0B)
                                    : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          _buildActionButton(context, isDark),
                        ],
                      ),
                    ],
                  ),

                  // Progress Bar & Counter Controls for Counter/Timer habits
                  if (habit.type != HabitType.boolean) ...[
                    const SizedBox(height: 14),
                    _buildProgressSection(context, isDark),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, bool isDark) {
    final habit = widget.habit;
    final isCompleted = habit.isCompleted;

    if (habit.type == HabitType.boolean) {
      return GestureDetector(
        onTap: _handleTapToggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isCompleted ? AppColors.emeraldGradient : null,
            color: isCompleted
                ? null
                : (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated),
            border: Border.all(
              color: isCompleted
                  ? Colors.transparent
                  : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
              width: 1.8,
            ),
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isCompleted
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 20, key: ValueKey('done'))
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
          ),
        ),
      );
    } else {
      // Counter or Timer quick complete / increment
      return GestureDetector(
        onTap: _handleTapToggle,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isCompleted ? AppColors.emeraldGradient : null,
            color: isCompleted
                ? null
                : (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated),
            border: Border.all(
              color: isCompleted
                  ? Colors.transparent
                  : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
              width: 1.5,
            ),
          ),
          child: Icon(
            isCompleted ? Icons.check_rounded : Icons.check_rounded,
            color: isCompleted
                ? Colors.white
                : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
            size: 18,
          ),
        ),
      );
    }
  }

  Widget _buildProgressSection(BuildContext context, bool isDark) {
    final habit = widget.habit;
    final progress = habit.progressRatio;
    final isCompleted = habit.isCompleted;

    // Formatting progress text based on unit and step size
    String formattedProgress;
    String formattedTarget;
    if (habit.target == habit.target.roundToDouble() &&
        habit.currentProgress == habit.currentProgress.roundToDouble()) {
      formattedProgress = habit.currentProgress.toInt().toString();
      formattedTarget = habit.target.toInt().toString();
    } else {
      formattedProgress = habit.currentProgress.toStringAsFixed(1);
      formattedTarget = habit.target.toStringAsFixed(1);
    }

    final double stepSize = habit.target <= 5 ? 1.0 : (habit.target <= 50 ? 5.0 : 15.0);

    return Column(
      children: [
        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 8,
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated,
              valueColor: AlwaysStoppedAnimation<Color>(habit.color),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Value text + Quick Stepper buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  '$formattedProgress / $formattedTarget ${habit.unit}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isCompleted
                        ? AppColors.success
                        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                  ),
                ),
                if (isCompleted) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Goal Reached 🎯',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),

            // Stepper controls
            Row(
              children: [
                _buildMiniButton(
                  icon: Icons.remove_rounded,
                  onTap: () => widget.onDecrement(stepSize),
                  isDark: isDark,
                  color: habit.color,
                ),
                const SizedBox(width: 8),
                _buildMiniButton(
                  icon: Icons.add_rounded,
                  onTap: () => widget.onIncrement(stepSize),
                  isDark: isDark,
                  color: habit.color,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
