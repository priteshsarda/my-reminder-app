import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../../../shared/widgets/auth_background.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../state/profile_provider.dart';

/// Screen 4: Initial Profile Setup
/// Features:
/// - Profile avatar (optional)
/// - Name field (required)
/// - Continue button
/// - No app color selection, no PIN, no app lock, no passwords/emails
/// - Saves locally and navigates directly to Dashboard (AppRoutes.main)
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  String _selectedAvatar = 'avatar_1';
  bool _isSaving = false;

  final List<String> _avatars = const [
    'avatar_1',
    'avatar_2',
    'avatar_3',
    'avatar_4',
  ];

  @override
  void initState() {
    super.initState();
    String initialName = '';
    try {
      initialName = PreferencesRepository.instance.displayName;
      if (initialName.isEmpty) {
        initialName = 'Pritesh Sarda';
      }
      _selectedAvatar = PreferencesRepository.instance.avatarKey;
    } catch (_) {
      initialName = 'Pritesh Sarda';
    }
    _nameController = TextEditingController(text: initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isSaving = true);

    try {
      final repo = PreferencesRepository.instance;
      // 1. Save user profile locally
      await repo.setDisplayName(name);
      await repo.setAvatarKey(_selectedAvatar);
      await repo.setOnboardingCompleted(true);
      // 2. Mark initial setup complete only after saving succeeds
      await repo.setProfileSetupCompleted(true);

      // 3. Update riverpod profile state
      ref.read(profileProvider.notifier).completeProfileSetup(
            name: name,
            avatar: _selectedAvatar,
            accentColor: 0xFF6C4DFF,
          );

      if (!mounted) return;

      // 4. Navigate directly to Dashboard using route replacement
      Navigator.of(context).pushReplacementNamed(AppRoutes.main);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save profile: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showAvatarPicker() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose Profile Avatar',
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : const Color(0xFF1E1B4B),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _avatars.map((avatar) {
                  final isSelected = _selectedAvatar == avatar;
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedAvatar = avatar);
                      Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(36),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.12),
                        child: Icon(
                          _getAvatarIcon(avatar),
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
      },
      child: Scaffold(
        body: AuthBackground(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              key: const Key('profile_setup_back_button'),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : const Color(0xFF1E1B4B),
              ),
              onPressed: () {
                Navigator.of(context)
                    .pushReplacementNamed(AppRoutes.onboarding);
              },
            ),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header Title: Initial Setup
                Text(
                  'Initial Setup',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : const Color(0xFF1E1B4B),
                  ),
                ),
                const SizedBox(height: 4),

                // Subtitle: Let's personalize your app experience.
                Text(
                  "Let's personalize your app experience.",
                  style: TextStyle(
                    fontFamily: AppTypography.bodyFont,
                    fontSize: 14,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 28),

                // Avatar with Camera Badge
                Center(
                  child: Stack(
                    children: [
                      GestureDetector(
                        onTap: _showAvatarPicker,
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF6C4DFF)
                                .withValues(alpha: 0.12),
                            border: Border.all(
                              color: AppColors.primary,
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary
                                    .withValues(alpha: 0.22),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              _getAvatarIcon(_selectedAvatar),
                              size: 54,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: _showAvatarPicker,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.surfaceDark
                                    : Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF3B82F6)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Name Input Section: Your Full Name
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Full Name',
                      style: TextStyle(
                        fontFamily: AppTypography.headingFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      label: '',
                      hintText: 'Pritesh Sarda',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // Continue Button
                CustomButton(
                  key: const Key('profile_setup_continue_button'),
                  text: 'Continue',
                  isLoading: _isSaving,
                  onPressed: _onContinue,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getAvatarIcon(String avatarKey) {
    switch (avatarKey) {
      case 'avatar_2':
        return Icons.sentiment_satisfied_alt_rounded;
      case 'avatar_3':
        return Icons.face_rounded;
      case 'avatar_4':
        return Icons.tag_faces_rounded;
      case 'avatar_1':
      default:
        return Icons.person_rounded;
    }
  }
}
