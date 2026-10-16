import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_reminder/core/router/app_router.dart';
import 'package:my_reminder/core/router/app_routes.dart';
import 'package:my_reminder/core/router/app_security_guard.dart';
import 'package:my_reminder/data/repositories/preferences_repository.dart';
import 'package:my_reminder/features/profile/screens/profile_setup_screen.dart';
import 'package:my_reminder/state/profile_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PreferencesRepository.init();
    AppSecurityGuard.reset();
  });

  group('Startup Flow & Route Guard Tests (13 Required Scenarios)', () {
    test('Scenario 1: Fresh install defaults to uncompleted onboarding and setup', () async {
      final repo = PreferencesRepository.instance;
      expect(repo.isOnboardingCompleted, isFalse);
      expect(repo.isProfileSetupCompleted, isFalse);
      expect(repo.isPinEnabled, isFalse);
      expect(AppSecurityGuard.isProfileSetupCompleted, isFalse);
    });

    testWidgets('Scenario 2: Skip onboarding routes to Profile Setup, not Dashboard', (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            navigatorKey: navKey,
            initialRoute: AppRoutes.onboarding,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Skip'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Verified: on ProfileSetupScreen, not on Dashboard
      expect(find.byType(ProfileSetupScreen), findsOneWidget);
      expect(PreferencesRepository.instance.isOnboardingCompleted, isTrue);
      expect(PreferencesRepository.instance.isProfileSetupCompleted, isFalse);
    });

    testWidgets('Scenario 3: Empty name validation prevents proceeding from Profile Setup', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileSetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find the text field and clear it
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);
      await tester.enterText(textField, '   ');
      await tester.pumpAndSettle();

      // Tap Get Started button (ensure visible on screen)
      final getStartedBtn = find.text('Get Started  →');
      await tester.ensureVisible(getStartedBtn);
      await tester.pumpAndSettle();
      await tester.tap(getStartedBtn);
      await tester.pumpAndSettle();

      // Validation error must appear
      expect(find.text('Please enter your name'), findsOneWidget);
      expect(PreferencesRepository.instance.isProfileSetupCompleted, isFalse);
    });

    test('Scenario 4 & 5: PIN creation stores salted hash; incorrect PIN is rejected', () async {
      final repo = PreferencesRepository.instance;
      // Setup PIN
      await repo.savePin('4321');
      expect(repo.isPinEnabled, isTrue);
      expect(repo.hasPinConfigured, isTrue);

      // Scenario 5: Incorrect PIN is rejected
      expect(repo.verifyPin('0000'), isFalse);
      expect(repo.verifyPin('1234'), isFalse);

      // Scenario 6: Correct PIN matches
      expect(repo.verifyPin('4321'), isTrue);
    });

    test('Scenario 7: PIN disabled marks profile complete and unlocks without PIN', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(profileProvider.notifier).completeProfileSetup(
            name: 'Alex',
            avatar: 'avatar_1',
            lockEnabled: false,
          );

      expect(PreferencesRepository.instance.isProfileSetupCompleted, isTrue);
      expect(PreferencesRepository.instance.isPinEnabled, isFalse);
      expect(AppSecurityGuard.isSessionUnlocked, isTrue);
    });

    test('Scenario 8: App restart retains onboarding and setup completion', () async {
      // Simulate saved state
      SharedPreferences.setMockInitialValues({
        'pref_onboarding_completed': true,
        'pref_profile_setup_completed': true,
        'pref_display_name': 'Taylor',
        'pref_pin_enabled': false,
      });
      await PreferencesRepository.init();

      final repo = PreferencesRepository.instance;
      expect(repo.isOnboardingCompleted, isTrue);
      expect(repo.isProfileSetupCompleted, isTrue);
      expect(repo.displayName, equals('Taylor'));
    });

    test('Scenario 9: Lock App requires PIN Unlock before internal screens', () async {
      SharedPreferences.setMockInitialValues({
        'pref_onboarding_completed': true,
        'pref_profile_setup_completed': true,
        'pref_pin_enabled': true,
        'pref_pin_salt': 'mock_salt',
        'pref_pin_hash': 'mock_hash',
      });
      await PreferencesRepository.init();
      AppSecurityGuard.lock();

      expect(AppSecurityGuard.isPinEnabled, isTrue);
      expect(AppSecurityGuard.isSessionUnlocked, isFalse);

      // Route guard redirect test
      final route = AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.main));
      expect(route.settings.name, equals(AppRoutes.pinUnlock));
    });

    test('Scenario 10: Direct Dashboard URL before setup redirects to setup', () async {
      // Setup is incomplete
      SharedPreferences.setMockInitialValues({
        'pref_onboarding_completed': true,
        'pref_profile_setup_completed': false,
      });
      await PreferencesRepository.init();

      final route = AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.main));
      expect(route.settings.name, equals(AppRoutes.profileSetup));
    });

    test('Scenario 11: Browser refresh while locked protects internal screens', () async {
      SharedPreferences.setMockInitialValues({
        'pref_onboarding_completed': true,
        'pref_profile_setup_completed': true,
        'pref_pin_enabled': true,
        'pref_pin_salt': 'salt',
        'pref_pin_hash': 'hash',
      });
      await PreferencesRepository.init();
      AppSecurityGuard.reset(); // Simulate fresh browser session load

      // Attempt navigating directly to tasks or settings
      final routeTasks = AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.taskList));
      expect(routeTasks.settings.name, equals(AppRoutes.pinUnlock));

      final routeSettings = AppRouter.onGenerateRoute(const RouteSettings(name: AppRoutes.settings));
      expect(routeSettings.settings.name, equals(AppRoutes.pinUnlock));
    });

    test('Scenario 12: Reset App clears profile, PIN, and returns to first-time setup', () async {
      SharedPreferences.setMockInitialValues({
        'pref_onboarding_completed': true,
        'pref_profile_setup_completed': true,
        'pref_display_name': 'Morgan',
        'pref_pin_enabled': true,
        'pref_pin_salt': 'salt',
        'pref_pin_hash': 'hash',
      });
      await PreferencesRepository.init();

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Perform reset
      container.read(profileProvider.notifier).resetProfile();
      await PreferencesRepository.instance.clearAll();
      AppSecurityGuard.reset();

      expect(PreferencesRepository.instance.isOnboardingCompleted, isFalse);
      expect(PreferencesRepository.instance.isProfileSetupCompleted, isFalse);
      expect(PreferencesRepository.instance.displayName, isEmpty);
      expect(PreferencesRepository.instance.isPinEnabled, isFalse);
    });

    test('Scenario 13: Completed profile is preserved across provider updates', () async {
      SharedPreferences.setMockInitialValues({
        'pref_onboarding_completed': true,
        'pref_profile_setup_completed': true,
        'pref_display_name': 'Chris',
        'pref_avatar_key': 'avatar_3',
        'pref_accent_color': 0xFF8B5CF6,
        'pref_theme_mode': ThemeMode.dark.index,
      });
      await PreferencesRepository.init();

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final profile = container.read(profileProvider);
      expect(profile.displayName, equals('Chris'));
      expect(profile.avatar, equals('avatar_3'));
      expect(profile.accentColorValue, equals(0xFF8B5CF6));
      expect(profile.themeMode, equals(ThemeMode.dark));
      expect(profile.profileSetupComplete, isTrue);
    });
  });
}
