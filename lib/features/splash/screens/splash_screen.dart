import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/router/app_security_guard.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/repositories/preferences_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoScaleAnimation;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: Curves.easeOutBack,
      ),
    );

    _logoController.forward();

    // Initialize required local services in background without blocking or automatic navigation
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    if (!PreferencesRepository.isInitialized) {
      await PreferencesRepository.init();
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  void _navigateToNextScreen() {
    if (!mounted) return;

    if (!AppSecurityGuard.isProfileSetupCompleted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.main);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWideScreen = constraints.maxWidth > 580;
            final screenHeight = constraints.maxHeight;

            Widget splashContent = GestureDetector(
              onHorizontalDragEnd: (details) {
                // Swipe left navigates to Screen 2
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! < -60) {
                  _navigateToNextScreen();
                }
              },
              child: Stack(
                children: [
                  // 1. Soft white / lavender vertical gradient background matching design
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isDark
                              ? const [
                                  Color(0xFF0F0E1E),
                                  Color(0xFF14132E),
                                  Color(0xFF1B183E),
                                ]
                              : const [
                                  Color(0xFFFAF9FF),
                                  Color(0xFFF3EFFF),
                                  Color(0xFFECE7FE),
                                ],
                        ),
                      ),
                    ),
                  ),

                  // 2. Decorative ambient shapes & soft radial glows
                  Positioned(
                    top: -60,
                    right: -60,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            (isDark
                                    ? const Color(0xFF6366F1)
                                    : const Color(0xFF818CF8))
                                .withValues(alpha: isDark ? 0.22 : 0.16),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -60,
                    left: -50,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            (isDark
                                    ? const Color(0xFF7C3AED)
                                    : const Color(0xFFA78BFA))
                                .withValues(alpha: isDark ? 0.18 : 0.14),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Floating minimal ambient accent dots
                  Positioned(
                    top: 140,
                    left: 24,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 220,
                    right: 26,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFA78BFA).withValues(alpha: 0.3),
                      ),
                    ),
                  ),

                  // 3. Main Content: Matching splash-screen.png Screen 1
                  Positioned.fill(
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Column(
                          children: [
                            const Spacer(flex: 1),

                            // Top decorative 3-ray sparkle accents above the app logo
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Transform.rotate(
                                  angle: -0.4,
                                  child: Container(
                                    width: 3.5,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7C4DFF)
                                          .withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Transform.translate(
                                  offset: const Offset(0, -3),
                                  child: Container(
                                    width: 3.5,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7C4DFF)
                                          .withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Transform.rotate(
                                  angle: 0.4,
                                  child: Container(
                                    width: 3.5,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7C4DFF)
                                          .withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // 3D App Logo: assets/images/logo/app_logo.png
                            ScaleTransition(
                              scale: _logoScaleAnimation,
                              child: Container(
                                width: 92,
                                height: 92,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6C5CE7)
                                          .withValues(alpha: 0.22),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Image.asset(
                                    'assets/images/logo/app_logo.png',
                                    width: 92,
                                    height: 92,
                                    fit: BoxFit.contain,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      color: const Color(0xFF6C5CE7),
                                      child: const Icon(
                                        Icons.task_alt_rounded,
                                        size: 46,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // App Title: My Reminder
                            Text(
                              AppConstants.appName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTypography.headingFont,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : const Color(0xFF1E1B4B),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Tagline: Plan • Focus • Get Things Done
                            Text(
                              AppConstants.appTagline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTypography.bodyFont,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : const Color(0xFF64748B),
                              ),
                            ),

                            const Spacer(flex: 2),

                            // Central 3D Illustration: assets/images/splash/splash_illustration.png
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight:
                                    (screenHeight * 0.38).clamp(180, 320),
                                maxWidth: 330,
                              ),
                              child: Image.asset(
                                'assets/images/splash/splash_illustration.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox(height: 180),
                              ),
                            ),

                            const Spacer(flex: 2),

                            // Bottom Row: Page indicator dots & Next -> button (navigating to Screen 2)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 16.0,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // 3-dot indicator (Dot 1 active)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 22,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF818CF8)
                                              : const Color(0xFF5036D5),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF374151)
                                              : const Color(0xFFE2E0FA),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF374151)
                                              : const Color(0xFFE2E0FA),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Next -> Button
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      key: const Key('splash_next_button'),
                                      onTap: _navigateToNextScreen,
                                      borderRadius: BorderRadius.circular(28),
                                      child: Ink(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 22,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(28),
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFF6C4DFF),
                                              Color(0xFF5036D5),
                                            ],
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF5036D5)
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 14,
                                              offset: const Offset(0, 5),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Next',
                                              style: TextStyle(
                                                fontFamily:
                                                    AppTypography.headingFont,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );

            // Responsive Web Preview container matching mobile phone frame on wide viewports
            if (isWideScreen) {
              return Center(
                child: Container(
                  constraints:
                      const BoxConstraints(maxWidth: 420, maxHeight: 860),
                  margin:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.45 : 0.12),
                        blurRadius: 36,
                        offset: const Offset(0, 16),
                      ),
                    ],
                    border: Border.all(
                      color: isDark
                          ? AppColors.cardBorderDark
                          : AppColors.cardBorderLight,
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: splashContent,
                  ),
                ),
              );
            }

            return splashContent;
          },
        ),
      ),
    );
  }
}
