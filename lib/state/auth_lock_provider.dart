import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/router/app_security_guard.dart';
import '../data/repositories/preferences_repository.dart';
import 'profile_provider.dart';

class AuthLockState {
  final bool isSessionUnlocked;
  final int failedAttempts;
  final String? errorMessage;

  const AuthLockState({
    required this.isSessionUnlocked,
    this.failedAttempts = 0,
    this.errorMessage,
  });

  AuthLockState copyWith({
    bool? isSessionUnlocked,
    int? failedAttempts,
    String? errorMessage,
  }) {
    return AuthLockState(
      isSessionUnlocked: isSessionUnlocked ?? this.isSessionUnlocked,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      errorMessage: errorMessage,
    );
  }
}

class AuthLockNotifier extends Notifier<AuthLockState> {
  PreferencesRepository? get _repo {
    try {
      return PreferencesRepository.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  AuthLockState build() {
    final profile = ref.watch(profileProvider);
    // If lock is disabled in profile or no PIN configured, session is automatically unlocked
    final isLocked = profile.lockEnabled && profile.hasPinConfigured;
    final initiallyUnlocked = !isLocked || AppSecurityGuard.isSessionUnlocked;
    if (initiallyUnlocked) {
      AppSecurityGuard.unlock();
    }
    return AuthLockState(isSessionUnlocked: initiallyUnlocked);
  }

  bool unlockWithPin(String enteredPin) {
    final repo = _repo;
    if (repo == null || !repo.isPinEnabled || !repo.hasPinConfigured) {
      AppSecurityGuard.unlock();
      state = state.copyWith(isSessionUnlocked: true, errorMessage: null);
      return true;
    }

    final isValid = repo.verifyPin(enteredPin);
    if (isValid) {
      AppSecurityGuard.unlock();
      state = state.copyWith(
        isSessionUnlocked: true,
        failedAttempts: 0,
        errorMessage: null,
      );
      return true;
    } else {
      final newFailures = state.failedAttempts + 1;
      state = state.copyWith(
        failedAttempts: newFailures,
        errorMessage: 'Incorrect PIN. Try again.',
      );
      return false;
    }
  }

  void lockSession() {
    AppSecurityGuard.lock();
    state = state.copyWith(
      isSessionUnlocked: false,
      failedAttempts: 0,
      errorMessage: null,
    );
  }

  void unlockDirectly() {
    AppSecurityGuard.unlock();
    state = state.copyWith(
      isSessionUnlocked: true,
      failedAttempts: 0,
      errorMessage: null,
    );
  }

  void resetSession() {
    AppSecurityGuard.reset();
    state = const AuthLockState(isSessionUnlocked: true);
  }
}

final authLockProvider = NotifierProvider<AuthLockNotifier, AuthLockState>(() {
  return AuthLockNotifier();
});
