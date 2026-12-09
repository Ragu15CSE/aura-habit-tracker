# Aura • Habit Tracker

A psychology-powered Flutter habit tracker and guided routine engine built with **Material 3**, **Firebase Authentication**, and **Cloud Firestore**. Aura combines daily habit tracking (boolean, counter, and timer habits) with behavioral **Micro-Reflections**, **Blocker Intelligence**, **Guided Routine Flows**, and **XP/Quest gamification** across light and dark themes.

---

## Table of Contents

- [Key Features](#key-features)
- [End-to-End User Flow](#end-to-end-user-flow)
- [Architecture & Project Structure](#architecture--project-structure)
- [Data Models & Firestore Schema](#data-models--firestore-schema)
- [Tech Stack & Dependencies](#tech-stack--dependencies)
- [Getting Started](#getting-started)
- [Running Tests](#running-tests)
- [Platform Support](#platform-support)

---

## Key Features

- **Flexible Habit Tracking (`HabitType`)**:
  - **Boolean**: Simple daily check-off (e.g., workouts, clean diet).
  - **Counter**: Quantitative targets with incremental progress (e.g., `3.0 L` water, `20 pages` reading).
  - **Timer**: Duration-based habits with countdown support (e.g., `15 mins` meditation, `120 mins` deep work).
- **Psychology-Powered Micro-Reflections & Blocker Diagnostics**:
  - When a user cannot complete a habit, **Skip & Reflect** (`MicroReflectionModal`) captures the root blocker (`Energy`, `Time`, `Environment`, or `Motivation`) and encourages a **2-minute fallback step** with category-tailored suggestions.
  - `BlockerReportModal` aggregates reflections across habits, analyzes time-of-day skip patterns (morning, afternoon, evening), surfaces the primary blocker, and suggests schedule adjustments.
- **Guided Routine Flow (`RoutineFlowScreen`)**:
  - Step-by-step focus mode for executing habits sequentially with a live countdown timer (`+1 min`, play/pause), breathing animation, ambient atmosphere selector (`Zen Waves`, `Soft Rain`, `Pine Forest`, `Silent Focus`), and skip-to-reflect support.
- **4-Step Personalized Onboarding (`OnboardingSurveyScreen`)**:
  - Captures user identity, mantra, archetype avatar, focus pillars (`HabitCategory`), natural rhythm (`Early Riser`, `Mid-day Booster`, etc.), and starter habits before persisting to Firestore.
- **Analytics, Quests & Gamification**:
  - **Insights (`StatsScreen`)**: Daily completion rate, max streak, total check-ins, consistency score, Mon–Sun weekly bar chart, category breakdown, and Blocker Report access.
  - **Quests (`ChallengesScreen`)**: Dynamic challenge tracking (`30-Day Hydration Hero`, `14-Day Unbroken Streak`, `7-Day Mindful Silence`, `Atomic Reader Club`) with XP rewards and badges.
  - **Profile (`ProfileScreen`)**: Dynamic XP and leveling (`Habit Explorer`, `Habit Builder`, `Habit Master`), unlockable achievement badges, theme switcher (Dark/Light), notification/haptic toggles, and sign-out.
- **Instant Demo Mode**:
  - **Explore Demo User** on the login screen loads a pre-populated showcase profile (`Alex Rivera`) with 28 days of realistic sample habits and reflection history—no account required.

---

## End-to-End User Flow

```mermaid
flowchart TD
    A[App Launch - main.dart] --> B{Authenticated User?}
    B -- No --> C[LoginScreen]
    C -->|Sign In| D[Firebase Auth]
    C -->|Create Account| E[OtpService + EmailOtpScreen]
    E -->|6-Digit Code Verified| F[Firebase Auth Create User]
    C -->|Explore Demo User| G[Demo Profile + Sample Habits]

    D --> H{Onboarding Complete?}
    F --> H
    B -- Yes --> H

    H -- No --> I[OnboardingSurveyScreen - 4 Steps]
    I -->|Save Profile & Habits to Firestore| J[MainNavigationContainer]
    H -- Yes --> J
    G --> J

    J --> K[Today - HomeScreen]
    J --> L[Insights - StatsScreen]
    J --> M[Quests - ChallengesScreen]
    J --> N[Profile - ProfileScreen]
    J --> O[Center + Button - AddHabitModal]

    K -->|Start Routine| P[RoutineFlowScreen]
    K -->|Skip & Reflect| Q[MicroReflectionModal]
    L -->|View Diagnostics| R[BlockerReportModal]
```

1. **Startup & Session Restoration (`lib/main.dart`)**:
   - Initializes Firebase (`DefaultFirebaseOptions.currentPlatform`) and listens to `Auth().authStateChanges`.
   - If a Firebase user is already signed in, `FirestoreService` fetches their `UserProfile` and `Habit` collection.
2. **Authentication (`lib/screens/auth/`)**:
   - **Sign In**: Authenticates via `FirebaseAuth.signInWithEmailAndPassword` and supports password reset emails.
   - **Create Account**: Dispatches a 6-digit OTP via `OtpService` (5-minute expiry, 60-second resend cooldown, max 5 attempts) and verifies it in `EmailOtpScreen` before creating the Firebase account. *(Note: `OtpService` currently uses a simulated email delivery hook that logs the code to the debug console for development.)*
   - **Demo Mode**: Bypasses Firebase writes and runs locally with `UserProfile.defaultUser` and `Habit.sampleHabits`.
3. **Onboarding (`lib/screens/auth/onboarding_survey_screen.dart`)**:
   - New users complete 4 steps (Identity & Avatar → Focus Pillars & Rhythm → Starter Routine Setup → Commitment) and their profile + habits are batch-saved to Firestore.
4. **Daily Loop (`MainNavigationContainer`)**:
   - Floating bottom navigation switches between **Today**, **Insights**, **Quests**, and **Profile**, with a central gradient `+` button to add new habits.
   - Any habit creation, completion, progress update, micro-reflection, or deletion updates local state immediately and syncs to Firestore for authenticated users.

---

## Architecture & Project Structure

```text
lib/
├── main.dart                          # App entry point, Firebase init, auth routing, MainNavigationContainer
├── firebase_options.dart              # FlutterFire platform configuration (Web, Android, iOS, macOS, Windows)
├── models/
│   ├── habit.dart                     # Habit, HabitType, HabitCategory, BlockerCategory, MicroReflection, sampleHabits
│   └── user_profile.dart              # UserProfile model, avatar presets, factory constructors
├── services/
│   ├── auth_service.dart              # FirebaseAuth wrapper (sign in, sign up, password reset, error mapping)
│   ├── firestore_service.dart         # Cloud Firestore CRUD & batch operations for users and habits
│   └── otp_service.dart               # In-memory 6-digit OTP generator & verifier with cooldown/attempt limits
├── theme/
│   └── app_theme.dart                 # AppColors, gradients, and Material 3 light/dark ThemeData
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart          # Sign In / Create Account / Demo login / Forgot Password
│   │   ├── email_otp_screen.dart      # 6-digit OTP verification screen
│   │   └── onboarding_survey_screen.dart # 4-step user onboarding & routine builder
│   ├── home_screen.dart               # Today dashboard, calendar strip, category filter, habit list
│   ├── routine_flow_screen.dart       # Guided routine execution with timer & ambient atmosphere
│   ├── stats_screen.dart              # Analytics, weekly bar chart, category breakdown
│   ├── challenges_screen.dart         # Dynamic habit quests & XP rewards
│   └── profile_screen.dart            # User level, XP progress, badges, theme & app settings
└── widgets/
    ├── add_habit_modal.dart           # Create / edit habit bottom sheet
    ├── blocker_report_modal.dart      # Behavioral blocker diagnostics & time-of-day analysis
    ├── category_selector.dart         # Horizontal habit category filter chips
    ├── habit_card.dart                # Interactive habit card (check, increment/decrement, reflect)
    ├── habit_details_modal.dart       # Detailed habit stats, target editor, delete/skip actions
    ├── hero_progress_card.dart        # Daily momentum summary card
    ├── micro_reflection_modal.dart    # Blocker picker & 2-minute fallback step logger
    ├── routine_flow_card.dart         # Entry card to launch guided routine flow
    └── weekly_calendar_strip.dart     # Interactive 7-day date selector
```

---

## Data Models & Firestore Schema

Cloud Firestore stores data per authenticated user under the `users` collection:

- **`users/{userId}`** (`UserProfile`):
  - `id`, `name`, `email`, `avatar`, `bioOrMantra`
  - `focusAreas` (`List<String>` of `HabitCategory` names)
  - `routineStyle`, `dailyCommitment`, `xp`, `level`
  - `joinedDate` (ISO-8601), `hasCompletedOnboarding`, `notificationsEnabled`, `hapticFeedbackEnabled`, `updatedAt` (server timestamp)
- **`users/{userId}/habits/{habitId}`** (`Habit`):
  - `id`, `title`, `subtitle`, `category`, `type` (`boolean` | `counter` | `timer`)
  - `currentProgress`, `target`, `unit`, `streak`, `bestStreak`, `frequency`, `motivationalTip`
  - `iconCodePoint`, `iconFontFamily`, `iconFontPackage`, `colorValue`, `gradientColors`
  - `reminderHour`, `reminderMinute`
  - `completedDates` (`List<String>` ISO-8601 timestamps)
  - `reflections` (`List<Map>` serialized `MicroReflection` objects containing `blocker`, `twoMinuteStep`, `completedTwoMinuteStep`, `scheduledHour`, `scheduledMinute`, `date`)
  - `updatedAt` (server timestamp)

---

## Tech Stack & Dependencies

Defined in [`pubspec.yaml`](pubspec.yaml):

| Package | Version | Purpose |
| :--- | :--- | :--- |
| `flutter` | SDK (`>=3.3.0 <4.0.0`) | Cross-platform UI framework (Material 3) |
| `firebase_core` | `^2.32.0` | Firebase initialization |
| `firebase_auth` | `^4.20.0` | Email/password authentication & session state |
| `cloud_firestore` | `^4.17.5` | Cloud persistence for user profiles & habits |
| `google_fonts` | `^6.3.0` | `Plus Jakarta Sans` typography |
| `intl` | `^0.20.2` | Date and time formatting |
| `cupertino_icons` | `^1.0.6` | iOS-style icon set |
| `flutter_lints` | `^3.0.0` | Recommended static analysis rules (`analysis_options.yaml`) |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `>=3.3.0 <4.0.0`)
- A configured target device (Chrome/Web, Windows, Android emulator, or iOS simulator)
- *(Optional)* Your own Firebase project if replacing the pre-configured [`lib/firebase_options.dart`](lib/firebase_options.dart) (`aura-habit-tracker-aeb37`)

### Installation & Running

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```
2. **Run the app**:
   ```bash
   flutter run
   ```
   To target a specific platform (e.g., Chrome or Windows):
   ```bash
   flutter run -d chrome
   flutter run -d windows
   ```
3. **Explore without an account**:
   - On the login screen, tap **Explore Demo User ⚡** to launch the full app with pre-loaded sample habits and reflection diagnostics.

---

## Running Tests

Widget tests are located in [`test/widget_test.dart`](test/widget_test.dart) and cover authentication controls, demo login, and the 4-step onboarding survey flow.

Run the test suite with:

```bash
flutter test
```

Run static analysis with:

```bash
flutter analyze
```

---

## Platform Support

Configured in [`lib/firebase_options.dart`](lib/firebase_options.dart):

- **Web** (`web/`)
- **Android** (`android/`)
- **iOS** (`ios/`)
- **macOS** (`macos/`)
- **Windows** (`windows/`)

> **Note:** `DefaultFirebaseOptions` does not currently include a configuration for **Linux**.
