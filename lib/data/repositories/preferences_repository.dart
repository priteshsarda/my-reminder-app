import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository for managing 100% offline local preferences and security material.
class PreferencesRepository {
  static PreferencesRepository? _instance;
  final SharedPreferences _prefs;

  PreferencesRepository._(this._prefs);

  /// Check whether repository is initialized
  static bool get isInitialized => _instance != null;

  /// Global singleton instance initialized in `main()`
  static PreferencesRepository get instance {
    if (_instance == null) {
      throw StateError('PreferencesRepository has not been initialized. Call init() first.');
    }
    return _instance!;
  }

  /// Initialize the repository with SharedPreferences
  static Future<PreferencesRepository> init() async {
    final prefs = await SharedPreferences.getInstance();
    _instance = PreferencesRepository._(prefs);
    return _instance!;
  }

  /// Visible for testing to inject mock SharedPreferences
  @visibleForTesting
  static void setMockInstance(PreferencesRepository repository) {
    _instance = repository;
  }

  // --- Preference Keys ---
  static const String _keyOnboardingCompleted = 'pref_onboarding_completed';
  static const String _keyProfileSetupCompleted = 'pref_profile_setup_completed';
  static const String _keyDisplayName = 'pref_display_name';
  static const String _keyAvatarKey = 'pref_avatar_key';
  static const String _keyAccentColor = 'pref_accent_color';
  static const String _keyThemeMode = 'pref_theme_mode';
  static const String _keyPinEnabled = 'pref_pin_enabled';
  static const String _keyPinSalt = 'pref_pin_salt';
  static const String _keyPinHash = 'pref_pin_hash';

  // --- Onboarding ---
  bool get isOnboardingCompleted => _prefs.getBool(_keyOnboardingCompleted) ?? false;

  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs.setBool(_keyOnboardingCompleted, completed);
  }

  // --- Profile Setup ---
  bool get isProfileSetupCompleted => _prefs.getBool(_keyProfileSetupCompleted) ?? false;

  Future<void> setProfileSetupCompleted(bool completed) async {
    await _prefs.setBool(_keyProfileSetupCompleted, completed);
  }

  // --- Profile Details ---
  String get displayName => _prefs.getString(_keyDisplayName) ?? '';

  Future<void> setDisplayName(String name) async {
    await _prefs.setString(_keyDisplayName, name.trim());
  }

  String get avatarKey => _prefs.getString(_keyAvatarKey) ?? 'avatar_1';

  Future<void> setAvatarKey(String key) async {
    await _prefs.setString(_keyAvatarKey, key);
  }

  int get accentColorValue => _prefs.getInt(_keyAccentColor) ?? 0xFF6C4DFF;

  Future<void> setAccentColorValue(int colorValue) async {
    await _prefs.setInt(_keyAccentColor, colorValue);
  }

  ThemeMode get themeMode {
    final index = _prefs.getInt(_keyThemeMode);
    if (index == null || index < 0 || index >= ThemeMode.values.length) {
      return ThemeMode.system;
    }
    return ThemeMode.values[index];
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_keyThemeMode, mode.index);
  }

  // --- App Lock & PIN Security ---
  bool get isPinEnabled => _prefs.getBool(_keyPinEnabled) ?? false;

  Future<void> setPinEnabled(bool enabled) async {
    await _prefs.setBool(_keyPinEnabled, enabled);
  }

  /// Has a PIN verification hash been configured?
  bool get hasPinConfigured {
    final hash = _prefs.getString(_keyPinHash);
    final salt = _prefs.getString(_keyPinSalt);
    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  /// Securely stores PIN verification material using salted SHA-256 hash.
  /// Never stores plaintext PINs.
  Future<void> savePin(String pin) async {
    final salt = _generateSalt();
    final hash = _hashPin(pin, salt);
    await _prefs.setString(_keyPinSalt, salt);
    await _prefs.setString(_keyPinHash, hash);
    await _prefs.setBool(_keyPinEnabled, true);
  }

  /// Verifies entered PIN against stored salted hash.
  bool verifyPin(String enteredPin) {
    final salt = _prefs.getString(_keyPinSalt);
    final storedHash = _prefs.getString(_keyPinHash);
    if (salt == null || storedHash == null) return false;
    final enteredHash = _hashPin(enteredPin, salt);
    return enteredHash == storedHash;
  }

  /// Clears PIN verification material
  Future<void> removePin() async {
    await _prefs.remove(_keyPinSalt);
    await _prefs.remove(_keyPinHash);
    await _prefs.setBool(_keyPinEnabled, false);
  }

  /// Resets all local preferences and clears offline data
  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // --- Private Helpers ---
  String _generateSalt() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return base64Url.encode(values);
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }
}
