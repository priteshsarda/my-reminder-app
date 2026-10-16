import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';
import '../../features/app_lock/screens/pin_setup_screen.dart';
import '../../features/app_lock/screens/pin_unlock_screen.dart';
import '../../features/backup/screens/backup_screen.dart';
import '../../features/navigation/screens/main_scaffold_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/profile/screens/profile_setup_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/tasks/screens/task_detail_screen.dart';
import '../../features/tasks/screens/task_form_screen.dart';
import '../../features/tasks/screens/task_list_screen.dart';
import 'app_routes.dart';
import 'app_security_guard.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? AppRoutes.splash;

    // Splash route handling:
    // If profile setup is incomplete, start directly at Onboarding (Screens 1, 2, 3 in PageView).
    // If profile setup is complete, navigate directly to Dashboard.
    if (routeName == AppRoutes.splash) {
      if (!AppSecurityGuard.isProfileSetupCompleted) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      }
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const MainScaffoldScreen(),
      );
    }

    // Guard rule: If Profile setup is incomplete:
    if (!AppSecurityGuard.isProfileSetupCompleted) {
      if (routeName == AppRoutes.onboarding) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      }
      if (routeName == AppRoutes.profileSetup) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ProfileSetupScreen(),
        );
      }
      return MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.onboarding),
        builder: (_) => const OnboardingScreen(),
      );
    }

    // Normal navigation after Profile Setup is complete
    switch (routeName) {
      case AppRoutes.onboarding:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );

      case AppRoutes.profileSetup:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ProfileSetupScreen(),
        );

      case AppRoutes.main:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainScaffoldScreen(),
        );

      case AppRoutes.taskList:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const TaskListScreen(),
        );

      case AppRoutes.taskForm:
        final task = settings.arguments as TaskModel?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => TaskFormScreen(initialTask: task),
        );

      case AppRoutes.taskDetail:
        final task = settings.arguments as TaskModel;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => TaskDetailScreen(task: task),
        );

      case AppRoutes.settings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );

      case AppRoutes.backup:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const BackupScreen(),
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainScaffoldScreen(),
        );
    }
  }
}
