import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/hero_progress_card.dart';
import '../widgets/weekly_calendar_strip.dart';
import '../widgets/category_selector.dart';
import '../widgets/habit_card.dart';
import '../widgets/add_habit_modal.dart';
import '../widgets/habit_details_modal.dart';
import '../widgets/micro_reflection_modal.dart';
import '../widgets/routine_flow_card.dart';

class HomeScreen extends StatefulWidget {
  final UserProfile? user;
  final List<Habit> habits;
  final Function(Habit) onAddHabit;
  final Function(Habit) onUpdateHabit;
  final Function(String) onDeleteHabit;
  final VoidCallback onStateChanged;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Function(int) onNavigateTab;

  const HomeScreen({
    super.key,
    this.user,
    required this.habits,
    required this.onAddHabit,
    required this.onUpdateHabit,
    required this.onDeleteHabit,
    required this.onStateChanged,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onNavigateTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  HabitCategory _selectedCategory = HabitCategory.all;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _showAddHabitModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddHabitModal(
        onAddHabit: (newHabit) {
          widget.onAddHabit(newHabit);
          _showCelebrationSnackBar('New habit "${newHabit.title}" created! 🎯');
        },
      ),
    );
  }

  void _showEditHabitModal(Habit habit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddHabitModal(
        initialHabit: habit,
        onUpdateHabit: (updatedHabit) {
          widget.onUpdateHabit(updatedHabit);
          widget.onStateChanged();
          _showCelebrationSnackBar('Habit "${updatedHabit.title}" updated! ✨');
        },
      ),
    );
  }

  void _showMicroReflectionModal(Habit habit, [DateTime? date]) {
    final targetDate = date ?? _selectedDate;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MicroReflectionModal(
        habit: habit,
        date: targetDate,
        onSaveReflection: (reflection) {
          setState(() {
            habit.markSkipped(reflection);
            widget.onUpdateHabit(habit);
            widget.onStateChanged();
          });
          final xpMsg = reflection.completedTwoMinuteStep
              ? ' • +15 XP for 2-min step! ⚡'
              : '';
          _showCelebrationSnackBar('Micro-Reflection logged for "${habit.title}"! 💡$xpMsg');
        },
        onResetToPending: () {
          setState(() {
            habit.clearDateStatus(targetDate);
            widget.onUpdateHabit(habit);
            widget.onStateChanged();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Habit reset to pending', style: GoogleFonts.plusJakartaSans()),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  void _showHabitDetails(Habit habit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => HabitDetailsModal(
        habit: habit,
        onToggle: () {
          setState(() {
            habit.toggleCompletion();
            widget.onStateChanged();
          });
          _checkAllCompleted();
        },
        onSkipWithReflection: () => _showMicroReflectionModal(habit, _selectedDate),
        onEdit: () {
          Navigator.of(ctx).pop();
          _showEditHabitModal(habit);
        },
        onDelete: () {
          widget.onDeleteHabit(habit.id);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Habit removed', style: GoogleFonts.plusJakartaSans()),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        onUpdateTarget: (newTarget) {
          setState(() {
            habit.target = newTarget;
            widget.onStateChanged();
          });
        },
      ),
    );
  }

  void _checkAllCompleted() {
    final completedCount = widget.habits.where((h) => h.isCompleted).length;
    if (completedCount == widget.habits.length && widget.habits.isNotEmpty) {
      _showCelebrationSnackBar('Incredible! You completed all your habits for today! 🎉🔥');
    }
  }

  void _showCelebrationSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.stars_rounded, color: Colors.amberAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isViewingToday = _isSameDay(_selectedDate, today);

    // Filter habits by selected category
    final filteredHabits = widget.habits.where((h) {
      if (_selectedCategory == HabitCategory.all) return true;
      return h.category == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top App Bar & Greeting Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Avatar + Greeting + Theme Switch + Notifications
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Avatar + User Info
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onNavigateTab(3), // Jump to profile tab
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppColors.primaryGradient,
                                  ),
                                  child: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: isDark
                                        ? AppColors.darkSurfaceElevated
                                        : AppColors.lightSurfaceElevated,
                                    child: Text(
                                      (widget.user?.avatar ?? '⚡').isNotEmpty
                                          ? (widget.user?.avatar ?? '⚡')
                                          : '⚡',
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_getGreeting()}, ${(widget.user?.name ?? 'Alex').split(' ').first} ✨',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.lightTextPrimary,
                                          letterSpacing: -0.3,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.local_fire_department_rounded,
                                            color: Color(0xFFFF5722),
                                            size: 14,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              (widget.user?.bioOrMantra != null && widget.user!.bioOrMantra.isNotEmpty)
                                                  ? widget.user!.bioOrMantra
                                                  : '${widget.user?.routineStyle ?? 'Early Riser 🌅'} • ${widget.user?.dailyCommitment ?? 4} habits target',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Action Buttons: Theme Toggle & Add Habit
                        Row(
                          children: [
                            IconButton(
                              onPressed: widget.onToggleTheme,
                              icon: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Icon(
                                  widget.isDarkMode
                                      ? Icons.light_mode_rounded
                                      : Icons.dark_mode_rounded,
                                  key: ValueKey(widget.isDarkMode),
                                  color: isDark ? Colors.amberAccent : AppColors.primaryDark,
                                ),
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _showAddHabitModal,
                              icon: const Icon(Icons.add_rounded, color: Colors.white),
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Hero Momentum & Daily Progress Card
                    HeroProgressCard(
                      habits: widget.habits,
                      onTapDetails: () => widget.onNavigateTab(1),
                    ),
                    const SizedBox(height: 20),

                    // Guided Routine Flow Player Launcher Banner
                    RoutineFlowCard(
                      habits: widget.habits,
                      onHabitCompleted: (habit) {
                        widget.onUpdateHabit(habit);
                      },
                      onStateChanged: widget.onStateChanged,
                    ),
                    const SizedBox(height: 10),

                    // Weekly Interactive Calendar Strip
                    WeeklyCalendarStrip(
                      selectedDate: _selectedDate,
                      onSelectDate: (date) {
                        setState(() => _selectedDate = date);
                      },
                      habits: widget.habits,
                    ),
                    const SizedBox(height: 20),

                    // Category Selector Carousel
                    CategorySelector(
                      selectedCategory: _selectedCategory,
                      onSelectCategory: (cat) {
                        setState(() => _selectedCategory = cat);
                      },
                      habits: widget.habits,
                    ),
                    const SizedBox(height: 24),

                    // Section Title: "Today's Focus" + Counter Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              isViewingToday
                                  ? "Today's Focus"
                                  : DateFormat('EEEE, MMM d').format(_selectedDate),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${filteredHabits.length}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: _showAddHabitModal,
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                          label: Text(
                            'Add Habit',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Habit Items List
            if (filteredHabits.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 36,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No habits in this category yet',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Start building your consistency routine today.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _showAddHabitModal,
                          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                          label: Text(
                            'Create a Habit',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final habit = filteredHabits[index];
                      return HabitCard(
                        key: ValueKey(habit.id),
                        habit: habit,
                        onToggle: () {
                          setState(() {
                            habit.toggleCompletion();
                            widget.onStateChanged();
                          });
                          _checkAllCompleted();
                        },
                        onIncrement: (amount) {
                          setState(() {
                            habit.incrementProgress(amount);
                            widget.onStateChanged();
                          });
                          _checkAllCompleted();
                        },
                        onDecrement: (amount) {
                          setState(() {
                            habit.decrementProgress(amount);
                            widget.onStateChanged();
                          });
                        },
                        onTapDetails: () => _showHabitDetails(habit),
                        onEdit: () => _showEditHabitModal(habit),
                        onSkipWithReflection: () => _showMicroReflectionModal(habit, _selectedDate),
                      );
                    },
                    childCount: filteredHabits.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
