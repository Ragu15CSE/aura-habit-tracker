import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/habit.dart';
import 'package:flutter_application_1/models/user_profile.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Authentication: Login screen rendering, Sign In / Sign Up toggle, and Demo Login', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Initial build loads LoginScreen
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    // Verify brand logo & auth controls
    expect(find.text('AURA'), findsOneWidget);
    expect(find.text('Psychology-Powered Habit Engine'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    // 2. Test toggle to "Create Account"
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Your Name'), findsOneWidget);
    expect(find.text('Create Your Account 🚀'), findsOneWidget);

    // 3. Test toggle back to "Sign In"
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In to Aura ✨'), findsOneWidget);

    // 4. Test Demo Guest Login Button
    expect(find.text('Explore Demo User ⚡'), findsOneWidget);
    await tester.tap(find.text('Explore Demo User ⚡'));
    await tester.pumpAndSettle();

    // Verify entered main dashboard
    expect(find.text("Today's Momentum"), findsOneWidget);
    expect(find.text('Drink 3L Water'), findsOneWidget);
  });

  testWidgets('User Information Collection: 4-Step Onboarding Survey flow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Launch with new user requiring onboarding
    await tester.pumpWidget(HabitTrackerApp(
      initialUser: UserProfile.newGuestUser(
        name: 'Jordan Rivera',
        email: 'jordan.rivera@aura.app',
      ),
    ));
    await tester.pumpAndSettle();

    // Verify Step 1: Personal Identity
    expect(find.text('STEP 1 OF 4 • PERSONAL IDENTITY'), findsOneWidget);
    expect(find.text('Who is embarking on this journey?'), findsOneWidget);
    expect(find.text('Choose Your Archetype Avatar'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget); // Avatar label
    expect(find.text('Zen'), findsOneWidget);

    // Select 'Focus' avatar (🦊)
    await tester.tap(find.text('Focus'));
    await tester.pumpAndSettle();

    // Tap Continue to Step 2
    await tester.tap(find.text('Continue ➔'));
    await tester.pumpAndSettle();

    // Verify Step 2: Growth Pillars & Focus Areas
    expect(find.text('STEP 2 OF 4 • PILLARS & RHYTHM'), findsOneWidget);
    expect(find.text('Focus Pillars & Natural Rhythm'), findsOneWidget);
    expect(find.text('Health & Vitality'), findsOneWidget);
    expect(find.text('Mindfulness & Inner Zen'), findsOneWidget);
    expect(find.text('Deep Focus & Productivity'), findsOneWidget);

    // Select Deep Focus & Mid-day Booster
    await tester.tap(find.text('Deep Focus & Productivity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mid-day Booster ⚡'));
    await tester.pumpAndSettle();

    // Tap Continue to Step 3
    await tester.tap(find.text('Continue ➔'));
    await tester.pumpAndSettle();

    // Verify Step 3: Set Habits & Routine
    expect(find.text('STEP 3 OF 4 • BUILD YOUR ROUTINE'), findsOneWidget);
    expect(find.text('Set Your Habits & Routine'), findsOneWidget);
    expect(find.text('Drink 2.5L Fresh Water'), findsOneWidget);
    expect(find.text('Morning Meditation & Breathwork'), findsOneWidget);

    // Tap Continue to Step 4
    await tester.tap(find.text('Continue ➔'));
    await tester.pumpAndSettle();

    // Verify Step 4: Summary & Launch Confirmation
    expect(find.text('READY FOR TAKEOFF ✨'), findsOneWidget);
    expect(find.text('Your System is Assembled!'), findsOneWidget);
    expect(find.text('Anti-Failure Intelligence'), findsOneWidget);
    expect(find.text('Launch Habit Journey 🚀 (+100 XP)'), findsOneWidget);

    // Launch into Main App
    await tester.tap(find.text('Launch Habit Journey 🚀 (+100 XP)'));
    await tester.pumpAndSettle();

    // Verify in Dashboard with fresh clean user habits & personalized greeting
    expect(find.text("Today's Momentum"), findsOneWidget);
    expect(find.textContaining('Jordan ✨'), findsOneWidget);
    expect(find.text('Drink 2.5L Fresh Water'), findsOneWidget);
  });

  testWidgets('Profile Screen: Displays User Profile info & supports Sign Out', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HabitTrackerApp(
      initialUser: UserProfile.defaultUser,
    ));
    await tester.pumpAndSettle();

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Verify Profile content
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('alex.rivera@aura.app'), findsOneWidget);
    expect(find.text('"Consistency over intensity."'), findsOneWidget);
    expect(find.text('Rhythm Style'), findsOneWidget);
    expect(find.text('Early Riser 🌅'), findsOneWidget);

    // Scroll to Sign Out button
    final signOutButton = find.text('Sign Out / Switch Account');
    await tester.ensureVisible(signOutButton);
    await tester.pumpAndSettle();
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();

    // Verify Sign Out Confirmation Dialog
    expect(find.text('Sign Out of Aura?'), findsOneWidget);
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    // Verify returned to Login Screen
    expect(find.text('AURA'), findsOneWidget);
    expect(find.text('Sign In to Aura ✨'), findsOneWidget);
  });

  testWidgets('Habit Tracker App comprehensive UI, navigation & interaction tests', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Build and render in active session
    await tester.pumpWidget(HabitTrackerApp(initialUser: UserProfile.defaultUser));
    await tester.pumpAndSettle();

    // Verify key header & hero widgets
    expect(find.text("Today's Momentum"), findsOneWidget);
    expect(find.text('Drink 3L Water'), findsOneWidget);
    expect(find.text('Morning Meditation'), findsOneWidget);

    // Verify Routine Flow card
    expect(find.text('Start Flow'), findsOneWidget);

    // 2. Test Guided Routine Flow Player
    await tester.tap(find.text('Start Flow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Routine Flow Screen is loaded
    expect(find.textContaining('Step 1 of'), findsOneWidget);
    expect(find.text('Skip this habit for now'), findsOneWidget);

    // Test Complete & Next Step button
    await tester.tap(find.text('Complete & Next Step ➔'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Exit flow via close button
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Exit Routine Flow?'), findsOneWidget);

    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();

    // 3. Test Category Filtering by tapping Fitness
    await tester.tap(find.text('Fitness'));
    await tester.pumpAndSettle();
    expect(find.text('Full Body HIIT / Workout'), findsOneWidget);
    expect(find.text('Drink 3L Water'), findsNothing); // Filtered out

    // Reset back to All
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Drink 3L Water'), findsOneWidget);

    // 4. Test Habit Details & Edit Habit Option
    await tester.tap(find.text('Drink 3L Water'));
    await tester.pumpAndSettle();
    expect(find.text('28-Day Consistency Matrix'), findsOneWidget);
    expect(find.byIcon(Icons.edit_rounded), findsWidgets);

    // Tap the edit button inside details modal
    await tester.tap(find.byIcon(Icons.edit_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Habit'), findsOneWidget);

    // Enter updated title
    final titleFinder = find.widgetWithText(TextField, 'Drink 3L Water');
    await tester.enterText(titleFinder, 'Drink 3.5L Fresh Water');
    await tester.pumpAndSettle();

    // Scroll to Save Changes button & tap it
    final saveButtonFinder = find.text('Save Changes ✨');
    await tester.ensureVisible(saveButtonFinder);
    await tester.pumpAndSettle();
    await tester.tap(saveButtonFinder);
    await tester.pumpAndSettle();

    // Verify updated habit title is displayed
    expect(find.text('Drink 3.5L Fresh Water'), findsOneWidget);

    // 5. Test Tab Navigation to Insights
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Analytics & Insights'), findsOneWidget);
    expect(find.text('Weekly Performance'), findsOneWidget);

    // 6. Test Tab Navigation to Quests
    await tester.tap(find.text('Quests'));
    await tester.pumpAndSettle();
    expect(find.text('Habit Challenges 🏆'), findsOneWidget);
    expect(find.text('Active Challenges'), findsOneWidget);

    // 7. Test Tab Navigation to Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);

    // 8. Test Theme Mode Toggle
    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    // 9. Return to Today tab
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text("Today's Momentum"), findsOneWidget);
  });

  testWidgets('Micro-Reflection: 2-question modal logs blocker and 2-min step without punitive red X', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HabitTrackerApp(initialUser: UserProfile.defaultUser));
    await tester.pumpAndSettle();

    // Find the skip/reflect icon button on habit card
    final skipButtonFinder = find.byTooltip('Skip & Reflect').first;
    expect(skipButtonFinder, findsWidgets);

    await tester.tap(skipButtonFinder);
    await tester.pumpAndSettle();

    // Verify 2-question Micro-Reflection modal loaded
    expect(find.text('Micro-Reflection'), findsOneWidget);
    expect(find.text('What was the primary blocker?'), findsOneWidget);
    expect(find.text('Energy'), findsOneWidget);
    expect(find.text('Time'), findsOneWidget);
    expect(find.text('Environment'), findsOneWidget);
    expect(find.text('Motivation'), findsOneWidget);

    expect(find.text('What is the smallest step you could take right now in 2 minutes?'), findsOneWidget);

    // Select "Motivation" blocker
    await tester.tap(find.text('Motivation'));
    await tester.pumpAndSettle();

    // Enter a 2-minute step
    final stepInput = find.widgetWithText(TextField, '');
    if (stepInput.evaluate().isNotEmpty) {
      await tester.enterText(stepInput.first, 'Drink 1 glass of water right now');
      await tester.pumpAndSettle();
    }

    // Tap "Save Micro-Reflection 💡"
    final saveButton = find.text('Save Micro-Reflection 💡');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify habit shows supportive Reflected badge (not red X)
    expect(find.text('Reflected 💡'), findsWidgets);
  });

  testWidgets('Monthly Blocker Report: Displays psychological intelligence & reschedule action', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(HabitTrackerApp(initialUser: UserProfile.defaultUser));
    await tester.pumpAndSettle();

    // Navigate to Insights tab
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    // Verify Blocker Card exists
    expect(find.text('Monthly Blocker Report'), findsOneWidget);
    expect(
      find.text("You miss 'Morning Meditation' 80% of the time when it's scheduled for 9 PM. Try moving it to 7 AM."),
      findsOneWidget,
    );

    // Open full Monthly Blocker Report
    final openReportButton = find.text('View Full Monthly Blocker Report ➔');
    await tester.ensureVisible(openReportButton);
    await tester.tap(openReportButton);
    await tester.pumpAndSettle();

    // Verify elements in Blocker Report modal
    expect(find.text('Monthly Blocker Report'), findsWidgets);
    expect(find.text('AI BEHAVIORAL DIAGNOSTIC'), findsOneWidget);
    expect(find.text('Primary Blocker Distribution'), findsOneWidget);
    expect(find.text('Time-of-Day Vulnerability'), findsOneWidget);
    expect(find.text('Habit-Specific Blocker Breakdown'), findsOneWidget);
    expect(find.text('2-Minute Micro-Wins Journal'), findsOneWidget);

    // Verify one-tap reschedule recommendation button
    expect(find.text('Auto-Apply Recommended Schedule (7:30 AM)'), findsOneWidget);

    // Tap Auto-Reschedule button
    await tester.tap(find.text('Auto-Apply Recommended Schedule (7:30 AM)'));
    await tester.pumpAndSettle();

    // Close modal
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
  });

  testWidgets('Email OTP Verification Screen: Renders pin fields, target email and dev auto-fill', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    // Switch to Create Account
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Fill form
    final textFields = find.byType(TextFormField);
    await tester.enterText(textFields.at(0), 'Alex Tester');
    await tester.enterText(textFields.at(1), 'alex.tester@aura.app');
    await tester.enterText(textFields.at(2), 'securePass123');
    await tester.pumpAndSettle();

    // Tap submit -> should navigate to EmailOtpScreen
    await tester.tap(find.text('Create Your Account 🚀'));
    await tester.pumpAndSettle();

    // Verify EmailOtpScreen elements
    expect(find.text('Verify Your Email'), findsOneWidget);
    expect(find.text('alex.tester@aura.app'), findsOneWidget);
    expect(find.text('Verify & Activate Account 🚀'), findsOneWidget);
    expect(find.textContaining('Test Mode OTP'), findsOneWidget);
    expect(find.text('Auto Fill ⚡'), findsOneWidget);
  });

  testWidgets('Gmail/Google New User: Prompts Gmail, triggers Onboarding Survey, and starts with zero fresh data', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Initial build loads LoginScreen
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    // Switch to Create Account & enter Sarah's info
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    final textFields = find.byType(TextFormField);
    await tester.enterText(textFields.at(0), 'Sarah Connor');
    await tester.enterText(textFields.at(1), 'sarah.connor@gmail.com');
    await tester.pumpAndSettle();

    // Tap Google Sign-in button
    final googleBtn = find.text('Google');
    await tester.ensureVisible(googleBtn);
    await tester.pumpAndSettle();
    expect(googleBtn, findsOneWidget);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    // 2. Verify Onboarding Questionnaire Flow is opened
    expect(find.text('STEP 1 OF 4 • PERSONAL IDENTITY'), findsOneWidget);
    expect(find.text('Who is embarking on this journey?'), findsOneWidget);

    // Advance through onboarding questionnaire
    await tester.tap(find.text('Continue ➔'));
    await tester.pumpAndSettle();

    // Step 2: Pillars
    expect(find.text('STEP 2 OF 4 • PILLARS & RHYTHM'), findsOneWidget);
    await tester.tap(find.text('Continue ➔'));
    await tester.pumpAndSettle();

    // Step 3: Habits
    expect(find.text('STEP 3 OF 4 • BUILD YOUR ROUTINE'), findsOneWidget);
    await tester.tap(find.text('Continue ➔'));
    await tester.pumpAndSettle();

    // Step 4: Confirmation
    expect(find.text('READY FOR TAKEOFF ✨'), findsOneWidget);
    await tester.tap(find.text('Launch Habit Journey 🚀 (+100 XP)'));
    await tester.pumpAndSettle();

    // 3. Verify in main app dashboard with Sarah's name and completely clean zero state
    expect(find.text("Today's Momentum"), findsOneWidget);
    expect(find.textContaining('Sarah ✨'), findsOneWidget);
    expect(find.text('0 Days'), findsWidgets); // Best streak and Current streak are 0 Days for fresh user

    // 4. Verify Insights tab has 0% consistency and clean blocker state
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('0%'), findsWidgets); // Consistency score is 0%
    expect(find.text('0 Reflected 💡'), findsOneWidget);
    expect(find.text('Status: Smooth Sailing 🌱'), findsOneWidget);

    // 5. Verify Quests tab has 0-day progress on challenges
    await tester.tap(find.text('Quests'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of 7 days'), findsOneWidget);
    expect(find.textContaining('0 of 14 days'), findsOneWidget);
    expect(find.textContaining('0 of 21 days'), findsOneWidget);
    expect(find.textContaining('0 of 30 days'), findsOneWidget);

    // 6. Verify Profile tab starts at Level 1 with 100 XP starter bonus and clean badges
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sarah Connor'), findsOneWidget);
    expect(find.text('sarah.connor@gmail.com'), findsOneWidget);
    expect(find.text('Level 1 Progress'), findsOneWidget);
    expect(find.text('Earned Badges'), findsOneWidget);
    expect(find.textContaining('Habit Explorer'), findsOneWidget);
  });

  test('Firestore Serialization: UserProfile, Habit, and MicroReflection round-trip fidelity', () {
    // 1. UserProfile serialization
    final profile = UserProfile(
      id: 'usr_test_99',
      name: 'Maya Lin',
      email: 'maya@aura.app',
      avatar: '🦊',
      bioOrMantra: 'Crafting excellence daily.',
      focusAreas: const [HabitCategory.mindfulness, HabitCategory.productivity],
      routineStyle: 'Night Focus 🌙',
      dailyCommitment: 5,
      xp: 450,
      level: 2,
      joinedDate: DateTime(2026, 1, 15),
      hasCompletedOnboarding: true,
    );

    final profileMap = profile.toMap();
    final restoredProfile = UserProfile.fromMap(profileMap, 'usr_test_99');

    expect(restoredProfile.id, 'usr_test_99');
    expect(restoredProfile.name, 'Maya Lin');
    expect(restoredProfile.email, 'maya@aura.app');
    expect(restoredProfile.avatar, '🦊');
    expect(restoredProfile.bioOrMantra, 'Crafting excellence daily.');
    expect(restoredProfile.routineStyle, 'Night Focus 🌙');
    expect(restoredProfile.dailyCommitment, 5);
    expect(restoredProfile.xp, 450);
    expect(restoredProfile.level, 2);
    expect(restoredProfile.hasCompletedOnboarding, true);
    expect(restoredProfile.focusAreas.length, 2);

    // 2. MicroReflection serialization
    final reflection = MicroReflection(
      id: 'ref_101',
      habitId: 'hab_202',
      habitTitle: 'Deep Focus Work',
      date: DateTime(2026, 9, 8),
      scheduledTime: const TimeOfDay(hour: 14, minute: 30),
      blocker: BlockerCategory.energy,
      twoMinuteStep: 'Review 1 bullet point',
      completedTwoMinuteStep: true,
    );

    final reflectionMap = reflection.toMap();
    final restoredReflection = MicroReflection.fromMap(reflectionMap);

    expect(restoredReflection.id, 'ref_101');
    expect(restoredReflection.habitId, 'hab_202');
    expect(restoredReflection.habitTitle, 'Deep Focus Work');
    expect(restoredReflection.blocker, BlockerCategory.energy);
    expect(restoredReflection.twoMinuteStep, 'Review 1 bullet point');
    expect(restoredReflection.completedTwoMinuteStep, true);
    expect(restoredReflection.scheduledTime?.hour, 14);
    expect(restoredReflection.scheduledTime?.minute, 30);

    // 3. Habit serialization
    final habit = Habit(
      id: 'hab_202',
      title: 'Deep Focus Work',
      subtitle: '90 min flow session',
      category: HabitCategory.productivity,
      icon: Icons.bolt_rounded,
      color: Colors.amber,
      gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
      type: HabitType.timer,
      currentProgress: 45.0,
      target: 90.0,
      unit: 'mins',
      streak: 5,
      bestStreak: 12,
      completedDates: [DateTime(2026, 9, 7), DateTime(2026, 9, 6)],
      reflections: [reflection],
      reminderTime: const TimeOfDay(hour: 9, minute: 0),
      frequency: 'Weekdays',
      motivationalTip: 'Focus is a muscle.',
    );

    final habitMap = habit.toMap();
    final restoredHabit = Habit.fromMap(habitMap);

    expect(restoredHabit.id, 'hab_202');
    expect(restoredHabit.title, 'Deep Focus Work');
    expect(restoredHabit.category, HabitCategory.productivity);
    expect(restoredHabit.type, HabitType.timer);
    expect(restoredHabit.currentProgress, 45.0);
    expect(restoredHabit.target, 90.0);
    expect(restoredHabit.unit, 'mins');
    expect(restoredHabit.streak, 5);
    expect(restoredHabit.bestStreak, 12);
    expect(restoredHabit.completedDates.length, 2);
    expect(restoredHabit.reflections.length, 1);
    expect(restoredHabit.reminderTime?.hour, 9);
    expect(restoredHabit.reminderTime?.minute, 0);
  });
}

