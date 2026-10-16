import 'package:flutter/material.dart';

class UserProfile {
  final String id;
  final String displayName;
  final String avatar; // avatar preset key or initial
  final int accentColorValue;
  final ThemeMode themeMode;
  final bool onboardingComplete;
  final bool profileSetupComplete;
  final bool lockEnabled;
  final bool hasPinConfigured;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.displayName,
    this.avatar = 'avatar_1',
    this.accentColorValue = 0xFF6C4DFF,
    this.themeMode = ThemeMode.system,
    this.onboardingComplete = false,
    this.profileSetupComplete = false,
    this.lockEnabled = false,
    this.hasPinConfigured = false,
    required this.createdAt,
    required this.updatedAt,
  });

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? avatar,
    int? accentColorValue,
    ThemeMode? themeMode,
    bool? onboardingComplete,
    bool? profileSetupComplete,
    bool? lockEnabled,
    bool? hasPinConfigured,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      themeMode: themeMode ?? this.themeMode,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      profileSetupComplete: profileSetupComplete ?? this.profileSetupComplete,
      lockEnabled: lockEnabled ?? this.lockEnabled,
      hasPinConfigured: hasPinConfigured ?? this.hasPinConfigured,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Initial fresh profile for a first-time user
  static UserProfile fresh() {
    final now = DateTime.now();
    return UserProfile(
      id: 'local-user-1',
      displayName: '',
      avatar: 'avatar_1',
      accentColorValue: 0xFF6C4DFF,
      themeMode: ThemeMode.light,
      onboardingComplete: false,
      profileSetupComplete: false,
      lockEnabled: false,
      hasPinConfigured: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  // Initial default profile fallback
  static UserProfile defaultProfile() => fresh();
}
