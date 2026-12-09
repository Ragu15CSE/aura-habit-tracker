import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class AddHabitModal extends StatefulWidget {
  final Function(Habit)? onAddHabit;
  final Function(Habit)? onUpdateHabit;
  final Habit? initialHabit;

  const AddHabitModal({
    super.key,
    this.onAddHabit,
    this.onUpdateHabit,
    this.initialHabit,
  });

  bool get isEditing => initialHabit != null;

  @override
  State<AddHabitModal> createState() => _AddHabitModalState();
}

class _AddHabitModalState extends State<AddHabitModal> {
  late final TextEditingController _titleController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _targetController;
  late final TextEditingController _unitController;

  late HabitCategory _selectedCategory;
  late HabitType _selectedType;
  late int _selectedColorIndex;
  late int _selectedIconIndex;
  late String _selectedFrequency;
  late TimeOfDay? _reminderTime;

  final List<Map<String, dynamic>> _colorPalette = [
    {'color': AppColors.primary, 'gradient': AppColors.primaryGradient, 'name': 'Indigo'},
    {'color': AppColors.success, 'gradient': AppColors.emeraldGradient, 'name': 'Emerald'},
    {'color': AppColors.water, 'gradient': AppColors.cyanGradient, 'name': 'Cyan'},
    {'color': AppColors.flame, 'gradient': AppColors.flameGradient, 'name': 'Flame'},
    {'color': AppColors.mindfulness, 'gradient': AppColors.purpleGradient, 'name': 'Purple'},
    {'color': AppColors.fitness, 'gradient': AppColors.roseGradient, 'name': 'Rose'},
    {'color': AppColors.flameAmber, 'gradient': AppColors.amberGradient, 'name': 'Amber'},
  ];

  final List<IconData> _iconOptions = [
    Icons.water_drop_rounded,
    Icons.fitness_center_rounded,
    Icons.self_improvement_rounded,
    Icons.menu_book_rounded,
    Icons.wb_sunny_rounded,
    Icons.bedtime_rounded,
    Icons.directions_run_rounded,
    Icons.eco_rounded,
    Icons.laptop_chromebook_rounded,
    Icons.auto_stories_rounded,
    Icons.music_note_rounded,
    Icons.spa_rounded,
  ];

  final List<String> _frequencyOptions = [
    'Every day',
    'Weekdays',
    'Weekends',
    '3 times / week',
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.initialHabit;
    if (habit != null) {
      _titleController = TextEditingController(text: habit.title);
      _subtitleController = TextEditingController(text: habit.subtitle);
      _targetController = TextEditingController(
        text: habit.target == habit.target.roundToDouble()
            ? habit.target.toInt().toString()
            : habit.target.toString(),
      );
      _unitController = TextEditingController(text: habit.unit);
      _selectedCategory = habit.category;
      _selectedType = habit.type;

      final cIndex = _colorPalette.indexWhere((c) => (c['color'] as Color).value == habit.color.value);
      _selectedColorIndex = cIndex != -1 ? cIndex : 0;

      final iIndex = _iconOptions.indexOf(habit.icon);
      _selectedIconIndex = iIndex != -1 ? iIndex : 0;

      _selectedFrequency = _frequencyOptions.contains(habit.frequency)
          ? habit.frequency
          : 'Every day';
      _reminderTime = habit.reminderTime;
    } else {
      _titleController = TextEditingController();
      _subtitleController = TextEditingController();
      _targetController = TextEditingController(text: '1');
      _unitController = TextEditingController(text: 'times');
      _selectedCategory = HabitCategory.health;
      _selectedType = HabitType.boolean;
      _selectedColorIndex = 0;
      _selectedIconIndex = 0;
      _selectedFrequency = 'Every day';
      _reminderTime = const TimeOfDay(hour: 8, minute: 0);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a habit title',
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
          backgroundColor: AppColors.fitness,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final double targetVal = double.tryParse(_targetController.text.trim()) ?? 1.0;
    final colorData = _colorPalette[_selectedColorIndex];

    if (widget.isEditing && widget.initialHabit != null) {
      // Update existing habit
      final existing = widget.initialHabit!;
      final updatedHabit = existing.copyWith(
        title: title,
        subtitle: _subtitleController.text.trim().isNotEmpty
            ? _subtitleController.text.trim()
            : 'Daily consistency target',
        category: _selectedCategory,
        icon: _iconOptions[_selectedIconIndex],
        color: colorData['color'] as Color,
        gradient: colorData['gradient'] as LinearGradient,
        type: _selectedType,
        target: _selectedType == HabitType.boolean ? 1.0 : targetVal,
        unit: _selectedType == HabitType.boolean
            ? 'times'
            : (_unitController.text.trim().isNotEmpty ? _unitController.text.trim() : 'units'),
        reminderTime: _reminderTime,
        frequency: _selectedFrequency,
      );

      widget.onUpdateHabit?.call(updatedHabit);
    } else {
      // Create new habit
      final newHabit = Habit(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        subtitle: _subtitleController.text.trim().isNotEmpty
            ? _subtitleController.text.trim()
            : 'Daily consistency target',
        category: _selectedCategory,
        icon: _iconOptions[_selectedIconIndex],
        color: colorData['color'] as Color,
        gradient: colorData['gradient'] as LinearGradient,
        type: _selectedType,
        currentProgress: 0,
        target: _selectedType == HabitType.boolean ? 1.0 : targetVal,
        unit: _selectedType == HabitType.boolean
            ? 'times'
            : (_unitController.text.trim().isNotEmpty ? _unitController.text.trim() : 'units'),
        streak: 0,
        bestStreak: 0,
        reminderTime: _reminderTime,
        frequency: _selectedFrequency,
      );

      widget.onAddHabit?.call(newHabit);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Drag Handle & Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          widget.isEditing ? Icons.edit_note_rounded : Icons.add_circle_outline_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.isEditing ? 'Edit Habit' : 'Create New Habit',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Scrollable Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Input
                  _buildSectionLabel('Habit Title', isDark),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    autofocus: !widget.isEditing,
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Read 20 Pages, Drink Water...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightSurfaceElevated,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Subtitle / Description
                  _buildSectionLabel('Description or Motive', isDark),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _subtitleController,
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Expand knowledge, boost focus...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightSurfaceElevated,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Category Selection
                  _buildSectionLabel('Category', isDark),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HabitCategory.values
                        .where((c) => c != HabitCategory.all)
                        .map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return ChoiceChip(
                        label: Text(cat.label),
                        avatar: Icon(
                          cat.icon,
                          size: 16,
                          color: isSelected ? Colors.white : null,
                        ),
                        selected: isSelected,
                        onSelected: (val) {
                          if (val) setState(() => _selectedCategory = cat);
                        },
                        selectedColor: AppColors.primary,
                        backgroundColor: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.lightSurfaceElevated,
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected
                                ? Colors.transparent
                                : (isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.lightCardBorder),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),

                  // Goal Type
                  _buildSectionLabel('Goal Type', isDark),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildGoalTypeOption(
                        title: 'Check-off',
                        type: HabitType.boolean,
                        icon: Icons.check_circle_outline_rounded,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 10),
                      _buildGoalTypeOption(
                        title: 'Counter',
                        type: HabitType.counter,
                        icon: Icons.numbers_rounded,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 10),
                      _buildGoalTypeOption(
                        title: 'Timer',
                        type: HabitType.timer,
                        icon: Icons.timer_outlined,
                        isDark: isDark,
                      ),
                    ],
                  ),

                  if (_selectedType != HabitType.boolean) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Target Goal', isDark),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _targetController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: GoogleFonts.plusJakartaSans(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : AppColors.lightSurfaceElevated,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 4,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Unit (e.g. L, mins, pages)', isDark),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _unitController,
                                style: GoogleFonts.plusJakartaSans(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: _selectedType == HabitType.timer ? 'mins' : 'pages',
                                  filled: true,
                                  fillColor: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : AppColors.lightSurfaceElevated,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),

                  // Color Theme
                  _buildSectionLabel('Color Theme', isDark),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _colorPalette.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        final item = _colorPalette[idx];
                        final isSelected = _selectedColorIndex == idx;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColorIndex = idx),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: item['gradient'] as LinearGradient,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(color: Colors.white, width: 3)
                                  : null,
                              boxShadow: [
                                BoxShadow(
                                  color: (item['color'] as Color).withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white, size: 20)
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Icon Picker
                  _buildSectionLabel('Choose Icon', isDark),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: List.generate(_iconOptions.length, (idx) {
                      final icon = _iconOptions[idx];
                      final isSelected = _selectedIconIndex == idx;
                      final selectedColor = _colorPalette[_selectedColorIndex]['color'] as Color;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedIconIndex = idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? selectedColor.withOpacity(0.2)
                                : (isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? selectedColor
                                  : (isDark
                                      ? AppColors.darkCardBorder
                                      : AppColors.lightCardBorder),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Icon(
                            icon,
                            color: isSelected
                                ? selectedColor
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                            size: 24,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),

                  // Frequency & Reminder Row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('Frequency', isDark),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _selectedFrequency,
                              isExpanded: true,
                              dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                              style: GoogleFonts.plusJakartaSans(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              items: _frequencyOptions.map((f) {
                                return DropdownMenuItem(value: f, child: Text(f));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedFrequency = val);
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel('Reminder Time', isDark),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: _reminderTime ?? const TimeOfDay(hour: 8, minute: 0),
                                );
                                if (picked != null) {
                                  setState(() => _reminderTime = picked);
                                }
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkSurfaceElevated
                                      : AppColors.lightSurfaceElevated,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.notifications_active_outlined, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      _reminderTime != null
                                          ? _reminderTime!.format(context)
                                          : 'None',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Submit / Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: _colorPalette[_selectedColorIndex]['gradient'] as LinearGradient,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: (_colorPalette[_selectedColorIndex]['color'] as Color)
                                  .withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: Text(
                            widget.isEditing ? 'Save Changes ✨' : 'Create Habit ✨',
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
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label, bool isDark) {
    return Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      ),
    );
  }

  Widget _buildGoalTypeOption({
    required String title,
    required HabitType type,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
            if (type == HabitType.timer) {
              if (_targetController.text == '1' || _targetController.text.isEmpty) {
                _targetController.text = '15';
              }
              _unitController.text = 'mins';
            } else if (type == HabitType.counter) {
              if (_targetController.text == '1' || _targetController.text.isEmpty) {
                _targetController.text = '8';
              }
              _unitController.text = 'glasses';
            } else {
              _targetController.text = '1';
              _unitController.text = 'times';
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withOpacity(0.15)
                : (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? (isDark ? AppColors.darkTextPrimary : AppColors.primaryDark)
                      : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
