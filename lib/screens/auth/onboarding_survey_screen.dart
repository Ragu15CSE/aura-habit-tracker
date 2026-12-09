import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/habit.dart';
import '../../models/user_profile.dart';
import '../../theme/app_theme.dart';

class OnboardingSurveyScreen extends StatefulWidget {
  final UserProfile user;
  final Function(UserProfile updatedUser, List<Habit> initialHabits) onOnboardingComplete;
  final bool isDarkMode;

  const OnboardingSurveyScreen({
    super.key,
    required this.user,
    required this.onOnboardingComplete,
    required this.isDarkMode,
  });

  @override
  State<OnboardingSurveyScreen> createState() => _OnboardingSurveyScreenState();
}

class _OnboardingSurveyScreenState extends State<OnboardingSurveyScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 4;

  // Step 1: Identity & Avatar State
  late TextEditingController _nameController;
  late TextEditingController _mantraController;
  String _selectedAvatar = '⚡';

  // Step 2: Growth Pillars & Rhythm State
  final Set<HabitCategory> _selectedCategories = {
    HabitCategory.health,
    HabitCategory.mindfulness,
  };
  String _selectedRhythm = 'Early Riser 🌅';

  // Step 3: Habits & Routine Setup State
  late List<_RoutineHabitItem> _routineHabits;

  // Custom habit input dialog controllers
  final _customHabitTitleController = TextEditingController();
  HabitCategory _customHabitCategory = HabitCategory.health;
  TimeOfDay _customHabitTime = const TimeOfDay(hour: 8, minute: 0);

  // Mantra suggestions
  final List<String> _mantraSuggestions = [
    '1% better every single day.',
    'Consistency over perfection.',
    'Action creates clarity.',
    'Small habits compound into massive wins.',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _mantraController = TextEditingController(text: widget.user.bioOrMantra);
    _selectedAvatar = widget.user.avatar.isNotEmpty ? widget.user.avatar : '⚡';
    _routineHabits = _buildInitialHabitCandidates();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mantraController.dispose();
    _pageController.dispose();
    _customHabitTitleController.dispose();
    super.dispose();
  }

  List<_RoutineHabitItem> _buildInitialHabitCandidates() {
    return [
      _RoutineHabitItem(
        title: 'Drink 2.5L Fresh Water',
        subtitle: 'Optimal hydration for cognitive energy',
        category: HabitCategory.health,
        type: HabitType.counter,
        target: 2.5,
        unit: 'L',
        icon: Icons.water_drop_rounded,
        color: AppColors.water,
        gradient: AppColors.cyanGradient,
        reminderTime: const TimeOfDay(hour: 8, minute: 0),
        isSelected: true,
      ),
      _RoutineHabitItem(
        title: 'Morning Meditation & Breathwork',
        subtitle: 'Center intention & reduce daily cortisol',
        category: HabitCategory.mindfulness,
        type: HabitType.timer,
        target: 10.0,
        unit: 'mins',
        icon: Icons.self_improvement_rounded,
        color: AppColors.mindfulness,
        gradient: AppColors.purpleGradient,
        reminderTime: const TimeOfDay(hour: 7, minute: 30),
        isSelected: true,
      ),
      _RoutineHabitItem(
        title: 'Deep Work Focus Block',
        subtitle: 'Uninterrupted high-leverage output',
        category: HabitCategory.productivity,
        type: HabitType.timer,
        target: 45.0,
        unit: 'mins',
        icon: Icons.psychology_rounded,
        color: AppColors.primary,
        gradient: AppColors.primaryGradient,
        reminderTime: const TimeOfDay(hour: 9, minute: 30),
        isSelected: true,
      ),
      _RoutineHabitItem(
        title: 'Daily Movement & Workout',
        subtitle: 'Functional mobility, cardio, or strength',
        category: HabitCategory.fitness,
        type: HabitType.boolean,
        target: 1.0,
        unit: 'session',
        icon: Icons.fitness_center_rounded,
        color: AppColors.fitness,
        gradient: AppColors.roseGradient,
        reminderTime: const TimeOfDay(hour: 17, minute: 30),
        isSelected: true,
      ),
      _RoutineHabitItem(
        title: 'Evening Reading & Reflection',
        subtitle: '15 pages of philosophy or science',
        category: HabitCategory.productivity,
        type: HabitType.counter,
        target: 15.0,
        unit: 'pages',
        icon: Icons.menu_book_rounded,
        color: AppColors.flameAmber,
        gradient: AppColors.amberGradient,
        reminderTime: const TimeOfDay(hour: 21, minute: 0),
        isSelected: false,
      ),
    ];
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    } else {
      _finishOnboarding();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  void _showAddCustomHabitDialog(bool isDark) {
    _customHabitTitleController.clear();
    _customHabitCategory = HabitCategory.health;
    _customHabitTime = const TimeOfDay(hour: 8, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Add Habit to Routine',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _customHabitTitleController,
                autofocus: true,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. 10 Minute Morning Stretch',
                  hintStyle: GoogleFonts.plusJakartaSans(
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Reminder Time:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _customHabitTime,
                      );
                      if (picked != null) {
                        setModalState(() => _customHabitTime = picked);
                      }
                    },
                    icon: const Icon(Icons.alarm_rounded, size: 16, color: AppColors.primary),
                    label: Text(
                      _customHabitTime.format(context),
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final title = _customHabitTitleController.text.trim();
                    if (title.isEmpty) return;

                    setState(() {
                      _routineHabits.insert(
                        0,
                        _RoutineHabitItem(
                          title: title,
                          subtitle: 'Custom daily routine habit',
                          category: _customHabitCategory,
                          type: HabitType.boolean,
                          target: 1.0,
                          unit: 'done',
                          icon: Icons.check_circle_outline_rounded,
                          color: AppColors.primary,
                          gradient: AppColors.primaryGradient,
                          reminderTime: _customHabitTime,
                          isSelected: true,
                        ),
                      );
                    });
                    Navigator.of(ctx).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    'Add to My Routine ✨',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _finishOnboarding() {
    final updatedUser = widget.user.copyWith(
      name: _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : (widget.user.name.isNotEmpty ? widget.user.name : 'Aura Member'),
      avatar: _selectedAvatar,
      bioOrMantra: _mantraController.text.trim().isNotEmpty
          ? _mantraController.text.trim()
          : '1% better every single day.',
      focusAreas: _selectedCategories.toList(),
      routineStyle: _selectedRhythm,
      dailyCommitment: _routineHabits.where((h) => h.isSelected).length,
      xp: widget.user.xp + 100, // +100 Starter XP Bonus
      hasCompletedOnboarding: true,
    );

    // Build the user's fresh, clean selected habits
    final selectedItems = _routineHabits.where((h) => h.isSelected).toList();
    final List<_RoutineHabitItem> finalItems = selectedItems.isNotEmpty
        ? selectedItems
        : [_routineHabits.first];

    final customHabits = finalItems.asMap().entries.map((entry) {
      final idx = entry.key;
      final item = entry.value;
      return Habit(
        id: 'habit_user_${DateTime.now().millisecondsSinceEpoch}_$idx',
        title: item.title,
        subtitle: item.subtitle,
        category: item.category,
        type: item.type,
        target: item.target,
        unit: item.unit,
        currentProgress: 0.0, // Fresh progress for new user
        streak: 0, // Clean 0 streak for new user
        bestStreak: 0,
        color: item.color,
        gradient: item.gradient,
        icon: item.icon,
        reminderTime: item.reminderTime,
        completedDates: [],
        reflections: [],
        motivationalTip: 'Consistency over perfection. Make today count!',
      );
    }).toList();

    widget.onOnboardingComplete(updatedUser, customHabits);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _prevStep,
              )
            : null,
        title: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / _totalSteps,
                  backgroundColor: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_currentStep + 1}/$_totalSteps',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildStep1Identity(isDark),
          _buildStep2PillarsAndRhythm(isDark),
          _buildStep3RoutineHabitSetup(isDark),
          _buildStep4Launch(isDark),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _nextStep,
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
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _currentStep == _totalSteps - 1
                        ? 'Launch Habit Journey 🚀 (+100 XP)'
                        : 'Continue ➔',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // STEP 1: IDENTITY & AVATAR
  Widget _buildStep1Identity(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'STEP 1 OF 4 • PERSONAL IDENTITY',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Who is embarking on this journey?',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Personalize your Aura identity and choose your archetype avatar.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
          const SizedBox(height: 24),

          // Name Input
          Text(
            'Your Display Name',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Alex Rivera',
              prefixIcon: const Icon(Icons.person_rounded, color: AppColors.primary),
              filled: true,
              fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Avatar Selector Grid
          Text(
            'Choose Your Archetype Avatar',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: UserProfile.availableAvatars.map((av) {
              final isSelected = _selectedAvatar == av['id'];
              return GestureDetector(
                onTap: () => setState(() => _selectedAvatar = av['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.18)
                        : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                      width: isSelected ? 2.0 : 1.0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(av['id']!, style: const TextStyle(fontSize: 26)),
                      const SizedBox(height: 4),
                      Text(
                        av['label']!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppColors.primary
                              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Daily Mantra / Bio Input
          Text(
            'Daily Mantra / Core Affirmation',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _mantraController,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontStyle: FontStyle.italic,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. 1% better every single day.',
              prefixIcon: const Icon(Icons.format_quote_rounded, color: AppColors.flameAmber),
              filled: true,
              fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Quick Suggestion Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _mantraSuggestions.map((m) {
              return ActionChip(
                label: Text(
                  m,
                  style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600),
                ),
                onPressed: () => setState(() => _mantraController.text = m),
                backgroundColor: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // STEP 2: GROWTH PILLARS & LIFESTYLE RHYTHM
  Widget _buildStep2PillarsAndRhythm(bool isDark) {
    final pillars = [
      {
        'category': HabitCategory.health,
        'title': 'Health & Vitality',
        'desc': 'Optimal hydration, nutrition & physical energy',
        'icon': Icons.water_drop_rounded,
        'color': AppColors.water,
        'gradient': AppColors.cyanGradient,
      },
      {
        'category': HabitCategory.mindfulness,
        'title': 'Mindfulness & Inner Zen',
        'desc': 'Meditation, breathwork & emotional calm',
        'icon': Icons.self_improvement_rounded,
        'color': AppColors.mindfulness,
        'gradient': AppColors.purpleGradient,
      },
      {
        'category': HabitCategory.productivity,
        'title': 'Deep Focus & Productivity',
        'desc': 'Uninterrupted deep work blocks & high output',
        'icon': Icons.psychology_rounded,
        'color': AppColors.primary,
        'gradient': AppColors.primaryGradient,
      },
      {
        'category': HabitCategory.fitness,
        'title': 'Strength & Movement',
        'desc': 'Daily training, functional workouts & stamina',
        'icon': Icons.fitness_center_rounded,
        'color': AppColors.fitness,
        'gradient': AppColors.roseGradient,
      },
    ];

    final rhythms = [
      {'id': 'Early Riser 🌅', 'desc': 'Anchors routine around 6:00 AM - 8:30 AM', 'icon': Icons.wb_sunny_rounded},
      {'id': 'Mid-day Booster ⚡', 'desc': 'Peaks between 12:00 PM - 4:00 PM', 'icon': Icons.bolt_rounded},
      {'id': 'Night Focus 🌙', 'desc': 'Reflects and executes between 8:00 PM - 11:00 PM', 'icon': Icons.nightlight_round},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'STEP 2 OF 4 • PILLARS & RHYTHM',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Focus Pillars & Natural Rhythm',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Select your growth priorities and daily peak energy style.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Primary Growth Focus',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 10),

          ...pillars.map((p) {
            final cat = p['category'] as HabitCategory;
            final isSelected = _selectedCategories.contains(cat);
            final color = p['color'] as Color;

            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    if (_selectedCategories.length > 1) {
                      _selectedCategories.remove(cat);
                    }
                  } else {
                    _selectedCategories.add(cat);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.12)
                      : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? color
                        : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                    width: isSelected ? 2.0 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: p['gradient'] as LinearGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(p['icon'] as IconData, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['title'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            ),
                          ),
                          Text(
                            p['desc'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      color: isSelected ? color : (isDark ? Colors.white30 : Colors.black26),
                      size: 22,
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 18),

          Text(
            'Daily Peak Energy Rhythm',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 10),

          ...rhythms.map((r) {
            final isSelected = _selectedRhythm == r['id'];
            return GestureDetector(
              onTap: () => setState(() => _selectedRhythm = r['id'] as String),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.15)
                      : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      r['icon'] as IconData,
                      color: isSelected ? AppColors.primary : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        r['id'] as String,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // STEP 3: SET HABITS & ROUTINE
  Widget _buildStep3RoutineHabitSetup(bool isDark) {
    final activeCount = _routineHabits.where((h) => h.isSelected).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'STEP 3 OF 4 • BUILD YOUR ROUTINE',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Set Your Habits & Routine',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Select and customize the habits for your daily routine. All habits start fresh for your journey.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
          const SizedBox(height: 16),

          // Routine Summary Banner + Add Custom Habit Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$activeCount Habits in Routine',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _showAddCustomHabitDialog(isDark),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text(
                  '+ Add Custom',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Habit Cards List
          ..._routineHabits.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: item.isSelected
                    ? (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated)
                    : (isDark ? AppColors.darkSurface.withOpacity(0.5) : AppColors.lightSurface.withOpacity(0.5)),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: item.isSelected
                      ? item.color.withOpacity(0.6)
                      : (isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                  width: item.isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Checkbox(
                    value: item.isSelected,
                    activeColor: item.color,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    onChanged: (val) {
                      setState(() => item.isSelected = val ?? false);
                    },
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: item.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.icon, color: item.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                            decoration: item.isSelected ? null : TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Reminder Time Picker Chip
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: item.reminderTime,
                      );
                      if (picked != null) {
                        setState(() => item.reminderTime = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.alarm_rounded, size: 12, color: AppColors.flameAmber),
                          const SizedBox(width: 4),
                          Text(
                            item.reminderTime.format(context),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // STEP 4: CONFIRMATION & LAUNCH
  Widget _buildStep4Launch(bool isDark) {
    final activeCount = _routineHabits.where((h) => h.isSelected).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'READY FOR TAKEOFF ✨',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.success,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            'Your System is Assembled!',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Here is your customized routine with zero pre-filled baggage:',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
          const SizedBox(height: 20),

          // User Card Summary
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
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primary.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  alignment: Alignment.center,
                  child: Text(_selectedAvatar, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nameController.text.trim().isNotEmpty
                            ? _nameController.text.trim()
                            : 'Alex Rivera',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '"${_mantraController.text.trim()}"',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white70 : AppColors.primaryDark,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Routine Habits Configured Badge
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.playlist_add_check_rounded, color: AppColors.water, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$activeCount Custom Habits Configured',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      Text(
                        'Rhythm: $_selectedRhythm • Fresh 0-day clean start',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Intelligence Feature Highlight
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.psychology_alt_rounded, color: Color(0xFFF59E0B), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Anti-Failure Intelligence',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Skipped days trigger micro-reflections to diagnose blockers instead of showing red X marks.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Starter XP Grant Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.card_giftcard_rounded, color: AppColors.success, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '+100 Starter XP bonus unlocked for completing onboarding!',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF065F46),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutineHabitItem {
  final String title;
  final String subtitle;
  final HabitCategory category;
  final HabitType type;
  final double target;
  final String unit;
  final IconData icon;
  final Color color;
  final LinearGradient gradient;
  TimeOfDay reminderTime;
  bool isSelected;

  _RoutineHabitItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.type,
    required this.target,
    required this.unit,
    required this.icon,
    required this.color,
    required this.gradient,
    required this.reminderTime,
    this.isSelected = true,
  });
}
