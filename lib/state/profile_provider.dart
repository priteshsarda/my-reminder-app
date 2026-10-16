import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_profile_model.dart';
import '../data/repositories/preferences_repository.dart';

class ProfileNotifier extends Notifier<UserProfile> {
  PreferencesRepository? get _repo {
    try {
      return PreferencesRepository.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  UserProfile build() {
    final repo = _repo;
    if (repo == null) {
      return UserProfile.fresh();
    }

    final now = DateTime.now();
    return UserProfile(
      id: 'local-user-1',
      displayName: repo.displayName,
      avatar: repo.avatarKey,
      accentColorValue: repo.accentColorValue,
      themeMode: repo.themeMode,
      onboardingComplete: repo.isOnboardingCompleted,
      profileSetupComplete: repo.isProfileSetupCompleted,
      lockEnabled: repo.isPinEnabled,
      hasPinConfigured: repo.hasPinConfigured,
      createdAt: now,
      updatedAt: now,
    );
  }

  void updateDisplayName(String name) {
    final trimmed = name.trim();
    state = state.copyWith(
      displayName: trimmed,
      updatedAt: DateTime.now(),
    );
    _repo?.setDisplayName(trimmed);
  }

  void updateAvatar(String avatarKey) {
    state = state.copyWith(
      avatar: avatarKey,
      updatedAt: DateTime.now(),
    );
    _repo?.setAvatarKey(avatarKey);
  }

  void updateAccentColor(int colorValue) {
    state = state.copyWith(
      accentColorValue: colorValue,
      updatedAt: DateTime.now(),
    );
    _repo?.setAccentColorValue(colorValue);
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(
      themeMode: mode,
      updatedAt: DateTime.now(),
    );
    _repo?.setThemeMode(mode);
  }

  void completeOnboarding() {
    state = state.copyWith(
      onboardingComplete: true,
      updatedAt: DateTime.now(),
    );
    _repo?.setOnboardingCompleted(true);
  }

  void completeProfileSetup({
    required String name,
    required String avatar,
    int? accentColor,
    bool lockEnabled = false,
  }) {
    final trimmed = name.trim();
    state = state.copyWith(
      displayName: trimmed,
      avatar: avatar,
      accentColorValue: accentColor ?? state.accentColorValue,
      lockEnabled: lockEnabled,
      profileSetupComplete: true,
      updatedAt: DateTime.now(),
    );
    _repo?.setDisplayName(trimmed);
    _repo?.setAvatarKey(avatar);
    if (accentColor != null) {
      _repo?.setAccentColorValue(accentColor);
    }
    _repo?.setPinEnabled(lockEnabled);
    _repo?.setProfileSetupCompleted(true);
  }

  void setLockEnabled(bool enabled) {
    state = state.copyWith(
      lockEnabled: enabled,
      updatedAt: DateTime.now(),
    );
    _repo?.setPinEnabled(enabled);
  }

  void setHasPinConfigured(bool configured) {
    state = state.copyWith(
      hasPinConfigured: configured,
      lockEnabled: configured,
      updatedAt: DateTime.now(),
    );
  }

  void resetProfile() {
    state = UserProfile.fresh();
    _repo?.clearAll();
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(() {
  return ProfileNotifier();
});
