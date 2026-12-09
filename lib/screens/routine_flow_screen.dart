import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/micro_reflection_modal.dart';

class RoutineFlowScreen extends StatefulWidget {
  final String routineName;
  final List<Habit> habits;
  final Function(Habit) onHabitCompleted;
  final VoidCallback onStateChanged;

  const RoutineFlowScreen({
    super.key,
    required this.routineName,
    required this.habits,
    required this.onHabitCompleted,
    required this.onStateChanged,
  });

  @override
  State<RoutineFlowScreen> createState() => _RoutineFlowScreenState();
}

class _RoutineFlowScreenState extends State<RoutineFlowScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isRoutineFinished = false;

  // Timer state for timed habits
  Timer? _timer;
  int _timerSecondsRemaining = 0;
  int _timerTotalSeconds = 0;
  bool _isTimerRunning = false;

  // Ambient sound atmosphere selection
  String _selectedAtmosphere = '🌊 Zen Waves';
  final List<String> _atmospheres = [
    '🌊 Zen Waves',
    '🌧️ Soft Rain',
    '🌲 Pine Forest',
    '🔕 Silent Focus',
  ];

  // Breathing animation for zen feeling
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _breathingAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _initCurrentHabitState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathingController.dispose();
    super.dispose();
  }

  void _initCurrentHabitState() {
    _timer?.cancel();
    _isTimerRunning = false;

    if (_currentIndex < widget.habits.length) {
      final current = widget.habits[_currentIndex];
      if (current.type == HabitType.timer) {
        final remainingMins = (current.target - current.currentProgress).clamp(1.0, 120.0);
        _timerTotalSeconds = (remainingMins * 60).toInt();
        _timerSecondsRemaining = _timerTotalSeconds;
      }
    }
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      setState(() => _isTimerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_timerSecondsRemaining > 0) {
          setState(() {
            _timerSecondsRemaining--;
          });
        } else {
          t.cancel();
          setState(() => _isTimerRunning = false);
          _completeCurrentHabit();
        }
      });
    }
  }

  void _addMinute() {
    setState(() {
      _timerSecondsRemaining += 60;
      _timerTotalSeconds += 60;
    });
  }

  void _completeCurrentHabit() {
    final current = widget.habits[_currentIndex];
    current.currentProgress = current.target;
    final now = DateTime.now();
    if (!current.completedDates.any((d) => _isSameDay(d, now))) {
      current.completedDates.add(now);
      current.streak++;
      if (current.streak > current.bestStreak) {
        current.bestStreak = current.streak;
      }
    }

    widget.onHabitCompleted(current);
    widget.onStateChanged();

    _nextStep();
  }

  void _nextStep() {
    _timer?.cancel();
    if (_currentIndex < widget.habits.length - 1) {
      setState(() {
        _currentIndex++;
        _initCurrentHabitState();
      });
    } else {
      setState(() {
        _isRoutineFinished = true;
      });
    }
  }

  void _skipStep() {
    _timer?.cancel();
    final currentHabit = widget.habits[_currentIndex];
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MicroReflectionModal(
        habit: currentHabit,
        onSaveReflection: (reflection) {
          currentHabit.markSkipped(reflection);
          widget.onHabitCompleted(currentHabit);
          widget.onStateChanged();
        },
      ),
    ).then((_) {
      if (mounted) {
        _advanceAfterSkip();
      }
    });
  }

  void _advanceAfterSkip() {
    _timer?.cancel();
    if (_currentIndex < widget.habits.length - 1) {
      setState(() {
        _currentIndex++;
        _initCurrentHabitState();
      });
    } else {
      setState(() {
        _isRoutineFinished = true;
      });
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatTimerTime(int totalSecs) {
    final mins = totalSecs ~/ 60;
    final secs = totalSecs % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isRoutineFinished) {
      return _buildVictoryScreen();
    }

    final currentHabit = widget.habits[_currentIndex];
    final totalSteps = widget.habits.length;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF0B0F19),
              currentHabit.color.withOpacity(0.25),
              const Color(0xFF0B0F19),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar: Exit + Segmented Step Indicators
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => _confirmExit(context),
                          icon: const Icon(Icons.close_rounded, color: Colors.white70),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.08),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              widget.routineName.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white70,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Step ${_currentIndex + 1} of $totalSteps',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        // Atmosphere selector button
                        PopupMenuButton<String>(
                          initialValue: _selectedAtmosphere,
                          onSelected: (val) => setState(() => _selectedAtmosphere = val),
                          icon: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _selectedAtmosphere.split(' ').first,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          itemBuilder: (ctx) => _atmospheres.map((a) {
                            return PopupMenuItem(
                              value: a,
                              child: Text(
                                a,
                                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Segmented Step Progress Bar
                    Row(
                      children: List.generate(totalSteps, (idx) {
                        final isDone = idx < _currentIndex;
                        final isCurrent = idx == _currentIndex;
                        return Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            height: 5,
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.success
                                  : (isCurrent
                                      ? currentHabit.color
                                      : Colors.white.withOpacity(0.15)),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: isCurrent
                                  ? [
                                      BoxShadow(
                                        color: currentHabit.color.withOpacity(0.6),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              // Main Flow Content (Scrollable for smaller heights)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // Breathing Glowing Aura Icon Centerpiece
                      ScaleTransition(
                        scale: _breathingAnimation,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: currentHabit.gradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: currentHabit.color.withOpacity(0.55),
                                blurRadius: 36,
                                spreadRadius: 6,
                              ),
                            ],
                          ),
                          child: Icon(
                            currentHabit.icon,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Habit Title & Motive
                      Text(
                        currentHabit.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentHabit.subtitle,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category & Streak Pill
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: currentHabit.color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: currentHabit.color.withOpacity(0.4)),
                            ),
                            child: Row(
                              children: [
                                Icon(currentHabit.category.icon, color: currentHabit.color, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  currentHabit.category.label,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (currentHabit.streak > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF5722).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: Color(0xFFFF5722),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${currentHabit.streak}d Streak',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFFF5722),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Interactive Zone (Timer, Counter, or Check-off)
                      _buildInteractiveZone(currentHabit),
                      const SizedBox(height: 20),

                      // Habit Coach Tip Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.psychology_rounded, color: Colors.amberAccent, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                currentHabit.motivationalTip,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Bottom Action Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: Column(
                  children: [
                    // Main Complete & Next Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _completeCurrentHabit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: currentHabit.gradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: currentHabit.color.withOpacity(0.5),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Container(
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  _currentIndex == totalSteps - 1
                                      ? 'Finish Routine 🌟'
                                      : 'Complete & Next Step ➔',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Skip Button
                    TextButton(
                      onPressed: _skipStep,
                      child: Text(
                        'Skip this habit for now',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white54,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveZone(Habit habit) {
    if (habit.type == HabitType.timer) {
      final double progress = _timerTotalSeconds > 0
          ? (1.0 - (_timerSecondsRemaining / _timerTotalSeconds)).clamp(0.0, 1.0)
          : 0.0;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            // Circular countdown clock
            SizedBox(
              width: 140,
              height: 140,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 8,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.1)),
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      valueColor: AlwaysStoppedAnimation<Color>(habit.color),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTimerTime(_timerSecondsRemaining),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _isTimerRunning ? 'focusing...' : 'paused',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.white60,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Timer Controls: Play/Pause, +1 Min
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  onPressed: _addMinute,
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                  tooltip: 'Add 1 Minute',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.12),
                    padding: const EdgeInsets.all(12),
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: _toggleTimer,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: habit.color,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: habit.color.withOpacity(0.4),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isTimerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _isTimerRunning ? 'Pause' : 'Start Timer',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (habit.type == HabitType.counter) {
      final double progress = habit.progressRatio;
      final step = habit.target <= 5 ? 0.5 : (habit.target <= 20 ? 1.0 : 5.0);

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Log',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${habit.currentProgress.toStringAsFixed(1)} / ${habit.target.toInt()} ${habit.unit}',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 10,
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(habit.color),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Increment / Decrement Steppers
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildFlowStepperButton(
                  label: '- $step ${habit.unit}',
                  onTap: () {
                    setState(() => habit.decrementProgress(step));
                    widget.onStateChanged();
                  },
                  habit: habit,
                ),
                const SizedBox(width: 14),
                _buildFlowStepperButton(
                  label: '+ $step ${habit.unit}',
                  onTap: () {
                    setState(() => habit.incrementProgress(step));
                    widget.onStateChanged();
                  },
                  habit: habit,
                  isPrimary: true,
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      // Boolean check-off type
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: Column(
          children: [
            const Icon(Icons.task_alt_rounded, color: AppColors.success, size: 36),
            const SizedBox(height: 10),
            Text(
              'Ready for action?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Perform this habit now and tap complete when finished.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildFlowStepperButton({
    required String label,
    required VoidCallback onTap,
    required Habit habit,
    bool isPrimary = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isPrimary ? habit.color : Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildVictoryScreen() {
    final earnedXP = widget.habits.length * 40;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Celebration Icon
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroCardGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 64),
                ),
                const SizedBox(height: 28),

                Text(
                  'Flow Mastered! 🎉',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You successfully crushed all your queued habits in ${widget.routineName}!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),

                // Victory Stats Summary Row
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.darkCardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildVictoryStat(
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                        title: 'Habits Done',
                        value: '${widget.habits.length}',
                      ),
                      Container(width: 1, height: 32, color: Colors.white.withOpacity(0.12)),
                      _buildVictoryStat(
                        icon: Icons.diamond_rounded,
                        color: Colors.cyanAccent,
                        title: 'XP Earned',
                        value: '+$earnedXP XP',
                      ),
                      Container(width: 1, height: 32, color: Colors.white.withOpacity(0.12)),
                      _buildVictoryStat(
                        icon: Icons.local_fire_department_rounded,
                        color: const Color(0xFFFF5722),
                        title: 'Streak',
                        value: '+1 Day',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // Return Home Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: Text(
                          'Return to Dashboard ✨',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVictoryStat({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  void _confirmExit(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Exit Routine Flow?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Your progress on completed steps has been saved. Are you sure you want to exit the current flow session?',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Stay in Flow'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}
