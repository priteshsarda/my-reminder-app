import '../../data/repositories/preferences_repository.dart';

/// Centralized security guard for routing, deep links, and navigation protection.
class AppSecurityGuard {
  static bool _sessionUnlocked = false;

  /// Check if onboarding has been completed
  static bool get isOnboardingCompleted {
    try {
      return PreferencesRepository.instance.isOnboardingCompleted;
    } catch (_) {
      return false;
    }
  }

  /// Check if initial profile setup has been completed
  static bool get isProfileSetupCompleted {
    try {
      return PreferencesRepository.instance.isProfileSetupCompleted;
    } catch (_) {
      return false;
    }
  }

  /// Check if PIN app lock is enabled and configured with salt/hash
  static bool get isPinEnabled {
    try {
      final repo = PreferencesRepository.instance;
      return repo.isPinEnabled && repo.hasPinConfigured;
    } catch (_) {
      return false;
    }
  }

  /// Check if the current in-app session is unlocked
  static bool get isSessionUnlocked {
    if (!isPinEnabled) return true;
    return _sessionUnlocked;
  }

  /// Unlock the session in memory
  static void unlock() {
    _sessionUnlocked = true;
  }

  /// Lock the session in memory
  static void lock() {
    _sessionUnlocked = false;
  }

  /// Reset session lock state (used on app reset)
  static void reset() {
    _sessionUnlocked = false;
  }
}
