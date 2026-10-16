import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_reminder/app.dart';
import 'package:my_reminder/core/constants/app_constants.dart';
import 'package:my_reminder/features/navigation/screens/main_scaffold_screen.dart';
import 'package:my_reminder/features/onboarding/screens/onboarding_screen.dart';
import 'package:my_reminder/features/profile/screens/profile_setup_screen.dart';
import 'package:my_reminder/features/app_lock/screens/pin_setup_screen.dart';
import 'package:my_reminder/features/app_lock/screens/pin_unlock_screen.dart';
import 'package:my_reminder/features/tasks/screens/task_detail_screen.dart';
import 'package:my_reminder/features/settings/screens/settings_screen.dart';
import 'package:my_reminder/features/backup/screens/backup_screen.dart';
import 'package:my_reminder/data/models/task_model.dart';

void main() {
  testWidgets('Splash screen loads app title and tagline', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MyReminderApp(),
      ),
    );

    // Verify splash screen renders app title, tagline, and next navigation button
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);
    expect(find.byKey(const Key('splash_next_button')), findsOneWidget);

    // Allow animation to run
    await tester.pump(const Duration(milliseconds: 1000));
  });

  testWidgets('MainScaffold renders bottom navigation and dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MainScaffoldScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Bottom Navigation items
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify Dashboard greeting and metrics
    expect(find.textContaining('Hello,'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);

    // Verify floating action button exists
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Onboarding screen can navigate between pages', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OnboardingScreen(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Capture Tasks Effortlessly'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Tap Next
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Organize With Smart Calendar'), findsOneWidget);
  });

  testWidgets('Bottom navigation tab switching works smoothly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MainScaffoldScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap Calendar tab
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Schedule for'), findsOneWidget);

    // Tap Stats tab
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Completion Progress'), findsOneWidget);

    // Tap Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('ProfileSetupScreen renders form fields and avatar selection', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ProfileSetupScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);
    expect(find.text("Let's set up your profile"), findsOneWidget);
    expect(find.text('Your Name'), findsOneWidget);
    expect(find.text('App Lock (Optional)'), findsOneWidget);
    expect(find.text('Get Started  →'), findsOneWidget);
  });

  testWidgets('PinSetupScreen renders keypad and instructions', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: PinSetupScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Set 4-Digit PIN'), findsOneWidget);
    expect(find.text('Create a 4-digit PIN'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('PinUnlockScreen renders keypad and enter PIN prompt', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: PinUnlockScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Enter PIN'), findsOneWidget);
    expect(find.text('Unlock My Reminder'), findsOneWidget);
    expect(find.text('Use Fingerprint'), findsOneWidget);
  });

  testWidgets('TaskDetailScreen renders details, badges, and action buttons', (WidgetTester tester) async {
    final testTask = TaskModel(
      id: 'task-test-detail',
      title: 'Review Project Documentation',
      description: 'Ensure all verification steps are complete.',
      categoryId: 'work',
      priority: TaskPriority.high,
      scheduledAt: DateTime(2026, 10, 15, 14, 30),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TaskDetailScreen(task: testTask),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Task Details'), findsOneWidget);
    expect(find.text('Review Project Documentation'), findsOneWidget);
    expect(find.text('Ensure all verification steps are complete.'), findsOneWidget);
    expect(find.text('Mark Done'), findsOneWidget);
    expect(find.text('Snooze'), findsOneWidget);
    expect(find.text('Preview Reminder Notification Popup'), findsOneWidget);
  });

  testWidgets('SettingsScreen renders notification policy and snooze options', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Android Notification Guide'), findsOneWidget);
    expect(find.text('Default Snooze Duration'), findsOneWidget);
  });

  testWidgets('BackupScreen renders 100% offline notice and export/restore buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: BackupScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Backup & Restore'), findsOneWidget);
    expect(find.text('100% Offline Backups'), findsOneWidget);
    expect(find.text('Export My Reminder Data'), findsOneWidget);
    expect(find.text('Generate Export File'), findsOneWidget);
  });
}
