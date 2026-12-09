import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'models/habit.dart';
import 'models/user_profile.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/onboarding_survey_screen.dart';
import 'screens/home_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/challenges_screen.dart';
import 'screens/profile_screen.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'theme/app_theme.dart';
import 'widgets/add_habit_modal.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const HabitTrackerApp());
}

class HabitTrackerApp extends StatefulWidget {
  final UserProfile? initialUser; // Allows passing a user directly in testing or restoring session

  const HabitTrackerApp({super.key, this.initialUser});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  UserProfile? _currentUser;
  List<Habit>? _customHabits;
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialUser;

    try {
      final currentAuthUser = Auth().currentUser;
      if (currentAuthUser != null && _currentUser == null) {
        _currentUser = UserProfile.fromFirebaseUser(currentAuthUser);
        _fetchUserDataFromFirestore(currentAuthUser.uid);
      }

      _authSubscription = Auth().authStateChanges.listen((user) {
        if (!mounted) return;
        setState(() {
          if (user == null) {
            // When user signs out or has no session
            if (_currentUser != null && _currentUser!.hasCompletedOnboarding) {
              _currentUser = null;
              _customHabits = null;
            }
          } else {
            if (_currentUser == null) {
              _currentUser = UserProfile.fromFirebaseUser(user);
              _fetchUserDataFromFirestore(user.uid);
            }
          }
        });
      });
    } catch (_) {}
  }

  Future<void> _fetchUserDataFromFirestore(String userId) async {
    if (userId.isEmpty || userId == UserProfile.defaultUser.id) return;
    try {
      final savedProfile = await FirestoreService().getUserProfile(userId);
      final savedHabits = await FirestoreService().getUserHabits(userId);
      if (!mounted) return;
      setState(() {
        if (savedProfile != null) {
          _currentUser = savedProfile;
        }
        if (savedHabits.isNotEmpty) {
          _customHabits = savedHabits;
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void _handleLoginSuccess(UserProfile user) {
    setState(() {
      _currentUser = user;
    });
    if (user.id != UserProfile.defaultUser.id) {
      _fetchUserDataFromFirestore(user.id);
    }
  }

  void _handleOnboardingComplete(UserProfile updatedUser, List<Habit> tailoredHabits) {
    setState(() {
      _currentUser = updatedUser;
      _customHabits = tailoredHabits;
    });
    if (updatedUser.id != UserProfile.defaultUser.id) {
      FirestoreService().saveUserProfile(updatedUser);
      FirestoreService().saveAllHabits(updatedUser.id, tailoredHabits);
    }
  }

  void _handleLogOut() async {
    try {
      await Auth().signOut();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _currentUser = null;
        _customHabits = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _themeMode == ThemeMode.dark;

    Widget homeWidget;
    if (_currentUser == null) {
      homeWidget = LoginScreen(
        onLoginSuccess: _handleLoginSuccess,
        isDarkMode: isDark,
        onToggleTheme: _toggleTheme,
      );
    } else if (!_currentUser!.hasCompletedOnboarding) {
      homeWidget = OnboardingSurveyScreen(
        user: _currentUser!,
        onOnboardingComplete: _handleOnboardingComplete,
        isDarkMode: isDark,
      );
    } else {
      homeWidget = MainNavigationContainer(
        key: ValueKey('${_currentUser!.id}_${_customHabits?.length ?? 0}'),
        user: _currentUser!,
        initialHabits: _customHabits,
        isDarkMode: isDark,
        onToggleTheme: _toggleTheme,
        onLogOut: _handleLogOut,
      );
    }

    return MaterialApp(
      title: 'Aura • Habit Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: homeWidget,
    );
  }
}

class MainNavigationContainer extends StatefulWidget {
  final UserProfile user;
  final List<Habit>? initialHabits;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onLogOut;

  const MainNavigationContainer({
    super.key,
    required this.user,
    this.initialHabits,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onLogOut,
  });

  @override
  State<MainNavigationContainer> createState() => _MainNavigationContainerState();
}

class _MainNavigationContainerState extends State<MainNavigationContainer> {
  int _currentTabIndex = 0;
  late List<Habit> _habits;

  @override
  void initState() {
    super.initState();
    if (widget.initialHabits != null) {
      _habits = List<Habit>.from(widget.initialHabits!);
    } else if (widget.user.id == UserProfile.defaultUser.id) {
      _habits = Habit.sampleHabits;
    } else {
      _habits = [];
    }
  }

  @override
  void didUpdateWidget(MainNavigationContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.user.id != oldWidget.user.id || widget.initialHabits != oldWidget.initialHabits) {
      setState(() {
        if (widget.initialHabits != null) {
          _habits = List<Habit>.from(widget.initialHabits!);
        } else if (widget.user.id == UserProfile.defaultUser.id) {
          _habits = Habit.sampleHabits;
        } else {
          _habits = [];
        }
      });
    }
  }

  void _addHabit(Habit habit) {
    setState(() {
      _habits.insert(0, habit);
    });
    if (widget.user.id != UserProfile.defaultUser.id) {
      FirestoreService().saveHabit(widget.user.id, habit);
    }
  }

  void _deleteHabit(String id) {
    setState(() {
      _habits.removeWhere((h) => h.id == id);
    });
    if (widget.user.id != UserProfile.defaultUser.id) {
      FirestoreService().deleteHabit(widget.user.id, id);
    }
  }

  void _updateHabit(Habit updatedHabit) {
    setState(() {
      final index = _habits.indexWhere((h) => h.id == updatedHabit.id);
      if (index != -1) {
        _habits[index] = updatedHabit;
      }
    });
    if (widget.user.id != UserProfile.defaultUser.id) {
      FirestoreService().saveHabit(widget.user.id, updatedHabit);
    }
  }

  void _showAddHabitModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddHabitModal(
        onAddHabit: _addHabit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final screens = [
      HomeScreen(
        user: widget.user,
        habits: _habits,
        onAddHabit: _addHabit,
        onUpdateHabit: _updateHabit,
        onDeleteHabit: _deleteHabit,
        onStateChanged: () => setState(() {}),
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onNavigateTab: (index) => setState(() => _currentTabIndex = index),
      ),
      StatsScreen(
        habits: _habits,
        onUpdateHabit: _updateHabit,
      ),
      ChallengesScreen(
        habits: _habits,
      ),
      ProfileScreen(
        user: widget.user,
        habits: _habits,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onLogOut: widget.onLogOut,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: screens[_currentTabIndex],
      bottomNavigationBar: _buildFloatingBottomNav(isDark),
    );
  }

  Widget _buildFloatingBottomNav(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface.withOpacity(0.92) : AppColors.lightSurface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            index: 0,
            icon: Icons.grid_view_rounded,
            label: 'Today',
            isDark: isDark,
          ),
          _buildNavItem(
            index: 1,
            icon: Icons.insights_rounded,
            label: 'Insights',
            isDark: isDark,
          ),
          // Center Add Habit Action Button with Gradient & Shadow
          GestureDetector(
            onTap: _showAddHabitModal,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
          ),
          _buildNavItem(
            index: 2,
            icon: Icons.military_tech_rounded,
            label: 'Quests',
            isDark: isDark,
          ),
          _buildNavItem(
            index: 3,
            icon: Icons.person_rounded,
            label: 'Profile',
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    final isSelected = _currentTabIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentTabIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primary.withOpacity(0.2) : AppColors.primaryLight.withOpacity(0.15))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.primary
                    : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
