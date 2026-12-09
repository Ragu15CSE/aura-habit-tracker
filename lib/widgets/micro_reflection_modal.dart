import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class MicroReflectionModal extends StatefulWidget {
  final Habit habit;
  final DateTime? date;
  final Function(MicroReflection) onSaveReflection;
  final VoidCallback? onResetToPending;

  const MicroReflectionModal({
    super.key,
    required this.habit,
    this.date,
    required this.onSaveReflection,
    this.onResetToPending,
  });

  @override
  State<MicroReflectionModal> createState() => _MicroReflectionModalState();
}

class _MicroReflectionModalState extends State<MicroReflectionModal> {
  BlockerCategory? _selectedBlocker;
  late TextEditingController _stepController;
  bool _completedTwoMinuteStep = false;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final targetDate = widget.date ?? DateTime.now();
    final existing = widget.habit.getReflectionOnDate(targetDate);

    _selectedBlocker = existing?.blocker ?? BlockerCategory.energy;
    _stepController = TextEditingController(text: existing?.twoMinuteStep ?? '');
    _completedTwoMinuteStep = existing?.completedTwoMinuteStep ?? false;
  }

  @override
  void dispose() {
    _stepController.dispose();
    super.dispose();
  }

  List<String> _getQuickSuggestions() {
    switch (widget.habit.category) {
      case HabitCategory.health:
        return [
          'Drink half a glass of fresh water right now',
          'Fill up water bottle and place it on desk',
          'Take 3 deep breaths and relax shoulders',
        ];
      case HabitCategory.mindfulness:
        return [
          'Take 3 deep, mindful abdominal breaths',
          'Close eyes for 60 seconds in silence',
          'Do a 2-minute progressive neck and shoulder stretch',
        ];
      case HabitCategory.fitness:
        return [
          'Do 5 gentle stretches or 10 jumping jacks',
          'Hold a 30-second plank next to chair',
          'Put on workout shoes ready for next window',
        ];
      case HabitCategory.productivity:
        return [
          'Open document and write just 1 bullet point',
          'Jot down the #1 priority on a paper sticky',
          'Clear desk space of distractions for 2 minutes',
        ];
      case HabitCategory.morning:
        return [
          'Write down 1 thing I am genuinely grateful for',
          'Drink a cup of water or step near window light',
          'Set a supportive reminder for tomorrow morning',
        ];
      case HabitCategory.all:
        return [
          'Take 1 tiny, immediate 2-minute micro action',
          'Write down what triggered this blocker',
          'Prepare tools/environment for tomorrow',
        ];
    }
  }

  void _submitReflection() {
    if (_selectedBlocker == null) {
      setState(() {
        _validationError = 'Please select the primary blocker.';
      });
      return;
    }

    final stepText = _stepController.text.trim();
    if (stepText.isEmpty) {
      setState(() {
        _validationError = 'Please describe the smallest 2-minute step you can take.';
      });
      return;
    }

    final targetDate = widget.date ?? DateTime.now();
    final reflection = MicroReflection(
      id: 'refl_${DateTime.now().millisecondsSinceEpoch}',
      habitId: widget.habit.id,
      habitTitle: widget.habit.title,
      date: targetDate,
      scheduledTime: widget.habit.reminderTime,
      blocker: _selectedBlocker!,
      twoMinuteStep: stepText,
      completedTwoMinuteStep: _completedTwoMinuteStep,
    );

    widget.onSaveReflection(reflection);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final suggestions = _getQuickSuggestions();

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                10,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Empathy Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.psychology_alt_rounded,
                          color: Color(0xFFF59E0B),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Micro-Reflection',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'NO GUILT',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Skipping is data, not failure. Learn what got in your way.',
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
                  const SizedBox(height: 18),

                  // Habit context banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: widget.habit.color.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(widget.habit.icon, color: widget.habit.color, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.habit.title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                        if (widget.habit.reminderTime != null)
                          Text(
                            'Scheduled: ${widget.habit.reminderTime!.format(context)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Question 1: Blocker selection (Mandatory)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Q1',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'What was the primary blocker?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select the main obstacle that prevented you from completing this habit today.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4 Blocker Category Cards
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.5,
                    children: BlockerCategory.values.map((blocker) {
                      final isSelected = _selectedBlocker == blocker;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedBlocker = blocker;
                            _validationError = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? blocker.color.withOpacity(isDark ? 0.22 : 0.14)
                                : (isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? blocker.color
                                  : (isDark
                                      ? AppColors.darkCardBorder
                                      : AppColors.lightCardBorder),
                              width: isSelected ? 2.0 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: blocker.color.withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    blocker.icon,
                                    color: isSelected
                                        ? blocker.color
                                        : (isDark
                                            ? AppColors.darkTextMuted
                                            : AppColors.lightTextMuted),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    blocker.label,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? blocker.color
                                          : (isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.lightTextPrimary),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: blocker.color,
                                      size: 16,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                blocker.description,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                  height: 1.25,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Question 2: Smallest 2-Minute Step (Mandatory)
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Q2',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'What is the smallest step you could take right now in 2 minutes?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Shrink the habit to an effortless micro-version so your identity stays intact.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Text input for 2-minute step
                  TextField(
                    controller: _stepController,
                    maxLines: 2,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Do 2 deep breaths, drink 1 glass, read 1 sentence...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightSurfaceElevated,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
                      ),
                    ),
                    onChanged: (val) {
                      if (_validationError != null) {
                        setState(() => _validationError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 10),

                  // Quick Suggestion Chips
                  Text(
                    'Quick suggestions for this habit:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: suggestions.map((sug) {
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _stepController.text = sug;
                            _validationError = null;
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.bolt_rounded, size: 13, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  sug,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // Instant Momentum Checkbox: "I did this 2-min step right now!"
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _completedTwoMinuteStep
                          ? AppColors.success.withOpacity(0.14)
                          : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _completedTwoMinuteStep
                            ? AppColors.success.withOpacity(0.4)
                            : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _completedTwoMinuteStep,
                          activeColor: AppColors.success,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onChanged: (val) {
                            setState(() => _completedTwoMinuteStep = val ?? false);
                          },
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '⚡ I completed this 2-min step right now!',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _completedTwoMinuteStep
                                      ? AppColors.success
                                      : (isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary),
                                ),
                              ),
                              Text(
                                'Instant win for psychological momentum (+15 XP)',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_validationError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _validationError!,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.redAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Action Buttons
                  Row(
                    children: [
                      if (widget.onResetToPending != null) ...[
                        OutlinedButton(
                          onPressed: () {
                            widget.onResetToPending!();
                            Navigator.of(context).pop();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            side: BorderSide(
                              color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Clear'),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _submitReflection,
                          icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                          label: Text(
                            'Save Micro-Reflection 💡',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
