import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Three Swipeable Onboarding Screens with Centered Layout:
/// - Illustration -> Heading: ~14 px
/// - Heading -> Description: ~10 px
/// - Description -> Pagination: ~18 px
/// - Pagination -> Arrow: ~18 px
/// - Centered pagination dots (Active: #6C4DFF, Inactive: #DDD7F8)
/// - Screen 3: Horizontally centered purple circular right-arrow button
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoSlideTimer;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _startAutoSlideTimer();
  }

  void _startAutoSlideTimer() {
    _autoSlideTimer?.cancel();
    if (_hasNavigated || _currentPage >= 2) return;

    _autoSlideTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted || _hasNavigated) return;
      if (_currentPage < 2) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  void _resetAutoSlideTimer() {
    _autoSlideTimer?.cancel();
    _startAutoSlideTimer();
  }

  void _pauseAutoSlideTimer() {
    _autoSlideTimer?.cancel();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = null;
    _pageController.dispose();
    super.dispose();
  }

  void _onSkip() {
    if (_hasNavigated) return;
    _hasNavigated = true;
    _autoSlideTimer?.cancel();
    Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
  }

  void _onArrowPressed() {
    if (_hasNavigated) return;
    _hasNavigated = true;
    _autoSlideTimer?.cancel();
    Navigator.of(context).pushReplacementNamed(AppRoutes.profileSetup);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentPage > 0) {
          _pageController.previousPage(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
          );
        }
      },
      child: Scaffold(
        body: OnboardingBackground(
          isDark: isDark,
          child: SafeArea(
            child: Column(
              children: [
                // 1. Top Bar: Skip button at top right (no top Back button)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('onboarding_skip_button'),
                      onPressed: _onSkip,
                      style: TextButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFFA5B4FC)
                            : const Color(0xFF5036D5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Main PageView directly in Expanded: fills remaining vertical space
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollStartNotification) {
                        _pauseAutoSlideTimer();
                      } else if (notification is ScrollEndNotification) {
                        _resetAutoSlideTimer();
                      }
                      return false;
                    },
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (idx) {
                        setState(() => _currentPage = idx);
                        _resetAutoSlideTimer();
                      },
                      children: [
                        _buildScreen1(isDark),
                        _buildScreen2(isDark),
                        _buildScreen3(isDark),
                      ],
                    ),
                  ),
                ),

                // 3. Bottom controls: Centered pagination dots & Screen 3 arrow button
                _buildBottomControls(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bottom Controls: Centered Pagination Dots + Screen 3 Circular Right-Arrow Button
  /// Anchored at the bottom with consistent spacing and vertical stability
  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Centered Pagination Dots directly below description
          _buildPaginationDots(),
          const SizedBox(height: 14),

          // Screen 3 Circular Right-Arrow Button
          // 50px fixed-height container preserves vertical balance on Screens 1 & 2
          SizedBox(
            height: 50,
            child: Center(
              child: AnimatedOpacity(
                opacity: _currentPage == 2 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: IgnorePointer(
                  ignoring: _currentPage != 2,
                  child: _buildArrowButton(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Screen 1 — Splash / Welcome: Logo, title, tagline, 3D person illustration
  /// Header takes natural space; Illustration flexibly takes remaining vertical space
  Widget _buildScreen1(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableH = constraints.maxHeight;
        final isCompact = availableH < 440;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              // Top decorative sparkles, Logo, Title, Tagline
              _buildScreen1Header(isDark, isCompact),

              SizedBox(height: isCompact ? 8 : 12),

              // 3D Sitting Person Illustration: Flexibly fills all remaining height
              Expanded(
                child: Center(
                  child: _buildScreen1Illustration(isDark),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        );
      },
    );
  }

  /// Screen 1 Header Group (Logo, Title, Tagline, Sparkles)
  Widget _buildScreen1Header(bool isDark, bool isCompact) {
    final logoSize = isCompact ? 60.0 : 72.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top 3-ray sparkle accent above logo
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: -0.4,
              child: Container(
                width: 3.5,
                height: isCompact ? 6.5 : 8.0,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Transform.translate(
              offset: const Offset(0, -2.5),
              child: Container(
                width: 3.5,
                height: isCompact ? 8.5 : 10.0,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Transform.rotate(
              angle: 0.4,
              child: Container(
                width: 3.5,
                height: isCompact ? 6.5 : 8.0,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // 3D App Logo
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C5CE7).withValues(alpha: 0.20),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/logo/app_logo.png',
              width: logoSize,
              height: logoSize,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFF6C5CE7),
                child: Icon(
                  Icons.task_alt_rounded,
                  size: logoSize * 0.5,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),

        // App Title: My Reminder
        Text(
          AppConstants.appName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTypography.headingFont,
            fontSize: isCompact ? 22 : 25,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: isDark
                ? AppColors.textPrimaryDark
                : const Color(0xFF1E1B4B),
          ),
        ),
        const SizedBox(height: 3),

        // Tagline: Plan • Focus • Get Things Done
        Text(
          AppConstants.appTagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTypography.bodyFont,
            fontSize: isCompact ? 12.0 : 13.0,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
            color: isDark
                ? AppColors.textSecondaryDark
                : const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  /// Screen 1 Illustration with organic curved purple wave backdrop matching reference
  Widget _buildScreen1Illustration(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        final maxW = constraints.maxWidth;
        if (maxH <= 10 || maxW <= 10) return const SizedBox.shrink();

        return Stack(
          alignment: Alignment.center,
          children: [
            // Organic abstract lavender wave backdrop matching reference image
            Positioned(
              bottom: 0,
              left: 10,
              right: 10,
              height: (maxH * 0.76).clamp(80.0, maxH),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.elliptical(maxW * 0.45, maxH * 0.38),
                    topRight: Radius.elliptical(maxW * 0.55, maxH * 0.44),
                    bottomLeft: const Radius.circular(50),
                    bottomRight: const Radius.circular(50),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      (isDark ? const Color(0xFF2E1065) : const Color(0xFFEDE8FE))
                          .withValues(alpha: isDark ? 0.35 : 0.72),
                      (isDark ? const Color(0xFF1E1B4B) : const Color(0xFFE5DCFF))
                          .withValues(alpha: isDark ? 0.25 : 0.52),
                    ],
                  ),
                ),
              ),
            ),

            // Soft purple ambient radial glow
            Container(
              width: (maxH * 0.85).clamp(80.0, maxW),
              height: (maxH * 0.85).clamp(80.0, maxH),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isDark ? const Color(0xFF6C4DFF) : const Color(0xFFE5DCFF))
                        .withValues(alpha: isDark ? 0.22 : 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // High-resolution 3D seated person illustration
            Image.asset(
              'assets/images/splash/splash_illustration.png',
              fit: BoxFit.contain,
              height: maxH,
              width: maxW,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  /// Screen 2 — Stay Organized: 3D calendar & tasks illustration, heading, description
  Widget _buildScreen2(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableH = constraints.maxHeight;
        final isCompact = availableH < 440;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Top/Center: 3D Illustration flexibly fills remaining space
              Expanded(
                child: Center(
                  child: _buildScreen2Illustration(isDark),
                ),
              ),

              // Illustration -> Heading: ~14 px (12-16 px range)
              SizedBox(height: isCompact ? 10 : 14),

              // Heading: Stay Organized
              Text(
                'Stay Organized',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: isCompact ? 22 : 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : const Color(0xFF1E1B4B),
                ),
              ),

              // Heading -> Description: ~10 px (8-12 px range)
              SizedBox(height: isCompact ? 6 : 10),

              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Create tasks, set reminders and never miss important things.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.bodyFont,
                    fontSize: isCompact ? 13 : 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    height: 1.45,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        );
      },
    );
  }

  /// Screen 2 Illustration with soft lavender organic cloud backdrop matching reference
  Widget _buildScreen2Illustration(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        final maxW = constraints.maxWidth;
        if (maxH <= 10 || maxW <= 10) return const SizedBox.shrink();

        final cloudSize = (maxH * 0.82).clamp(80.0, maxW * 0.88);

        return Stack(
          alignment: Alignment.center,
          children: [
            // Soft lavender/purple organic cloud backdrop matching reference
            Container(
              width: cloudSize,
              height: cloudSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isDark ? const Color(0xFF4338CA) : const Color(0xFFE5DCFF))
                        .withValues(alpha: isDark ? 0.25 : 0.60),
                    (isDark ? const Color(0xFF312E81) : const Color(0xFFEDE8FE))
                        .withValues(alpha: isDark ? 0.15 : 0.35),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.70, 1.0],
                ),
              ),
            ),

            // Secondary soft shape for depth
            Positioned(
              top: maxH * 0.10,
              child: Container(
                width: cloudSize * 0.80,
                height: cloudSize * 0.80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark
                          ? const Color(0xFF1E1B4B)
                          : const Color(0xFFF3EFFF))
                      .withValues(alpha: isDark ? 0.20 : 0.50),
                ),
              ),
            ),

            // 3D Clipboard & Alarm Clock Illustration
            Image.asset(
              'assets/images/onboarding/onboarding_stay_organized.png',
              fit: BoxFit.contain,
              height: maxH,
              width: maxW,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/onboarding/onboarding_tasks.png',
                fit: BoxFit.contain,
                height: maxH,
                width: maxW,
                errorBuilder: (ctx, err, st) => Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C4DFF).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.checklist_rounded,
                      size: 64,
                      color: Color(0xFF6C4DFF),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Screen 3 — Plan Your Day: 3D calendar & bell illustration, heading, description
  Widget _buildScreen3(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableH = constraints.maxHeight;
        final isCompact = availableH < 440;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Top/Center: 3D Illustration flexibly fills remaining space
              Expanded(
                child: Center(
                  child: _buildScreen3Illustration(isDark),
                ),
              ),

              // Illustration -> Heading: ~14 px (12-16 px range)
              SizedBox(height: isCompact ? 10 : 14),

              // Heading: Plan Your Day
              Text(
                'Plan Your Day',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: isCompact ? 22 : 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : const Color(0xFF1E1B4B),
                ),
              ),

              // Heading -> Description: ~10 px (8-12 px range)
              SizedBox(height: isCompact ? 6 : 10),

              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Organize with calendar view and get timely notifications.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTypography.bodyFont,
                    fontSize: isCompact ? 13 : 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    height: 1.45,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        );
      },
    );
  }

  /// Screen 3 Illustration with soft lavender organic cloud backdrop matching reference
  Widget _buildScreen3Illustration(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        final maxW = constraints.maxWidth;
        if (maxH <= 10 || maxW <= 10) return const SizedBox.shrink();

        final cloudSize = (maxH * 0.82).clamp(80.0, maxW * 0.88);

        return Stack(
          alignment: Alignment.center,
          children: [
            // Soft lavender/purple organic cloud backdrop matching reference
            Container(
              width: cloudSize,
              height: cloudSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (isDark ? const Color(0xFF4338CA) : const Color(0xFFE5DCFF))
                        .withValues(alpha: isDark ? 0.25 : 0.60),
                    (isDark ? const Color(0xFF312E81) : const Color(0xFFEDE8FE))
                        .withValues(alpha: isDark ? 0.15 : 0.35),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.70, 1.0],
                ),
              ),
            ),

            // Secondary soft shape for depth
            Positioned(
              top: maxH * 0.10,
              child: Container(
                width: cloudSize * 0.80,
                height: cloudSize * 0.80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDark
                          ? const Color(0xFF1E1B4B)
                          : const Color(0xFFF3EFFF))
                      .withValues(alpha: isDark ? 0.20 : 0.50),
                ),
              ),
            ),

            // 3D Calendar & Notification Bell Illustration
            Image.asset(
              'assets/images/onboarding/onboarding_plan_day.png',
              fit: BoxFit.contain,
              height: maxH,
              width: maxW,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 180,
                decoration: BoxDecoration(
                  color: const Color(0xFF6C4DFF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Icon(
                    Icons.calendar_month_rounded,
                    size: 64,
                    color: Color(0xFF6C4DFF),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 2. Centered Pagination Dots:
  /// - Horizontally centered directly below the description
  /// - Active dot: Purple #6C4DFF (pill: 20x8)
  /// - Inactive dots: Lavender #DDD7F8 (circles: 8x8)
  /// - Animated on page change
  Widget _buildPaginationDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (dotIndex) {
        final isActive = dotIndex == _currentPage;
        return GestureDetector(
          onTap: () {
            _pageController.animateToPage(
              dotIndex,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 4.5),
            width: isActive ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: isActive
                  ? const Color(0xFF6C4DFF)
                  : const Color(0xFFDDD7F8),
            ),
          ),
        );
      }),
    );
  }

  /// 3. Horizontally centered Screen 3 right-arrow button
  Widget _buildArrowButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('onboarding_arrow_button'),
        onTap: _onArrowPressed,
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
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
                color: const Color(0xFF6C4DFF).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable decorative background matching the approved three-screen reference:
/// - Soft white-to-lavender vertical gradient (#F8F9FD -> #F3EFFF -> #EDE7FC)
/// - Large pale lavender curved shapes at top-right and top-left
/// - Grounding bottom curved wave shape
/// - Central ambient soft purple radial glow
class OnboardingBackground extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const OnboardingBackground({
    super.key,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Base gradient
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [
                        Color(0xFF0C0B1B),
                        Color(0xFF12102C),
                        Color(0xFF18153A),
                      ]
                    : const [
                        Color(0xFFF8F9FD),
                        Color(0xFFF3EFFF),
                        Color(0xFFEDE7FC),
                      ],
                stops: const [0.0, 0.50, 1.0],
              ),
            ),
          ),
        ),

        // 2. Large top-right translucent lavender curved shape extending beyond edge
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 280,
            height: 260,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.elliptical(260, 220),
              ),
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.0,
                colors: [
                  (isDark ? const Color(0xFF6366F1) : const Color(0xFFE5DCFF))
                      .withValues(alpha: isDark ? 0.22 : 0.60),
                  (isDark ? const Color(0xFF4F46E5) : const Color(0xFFF3EFFF))
                      .withValues(alpha: isDark ? 0.10 : 0.25),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.65, 1.0],
              ),
            ),
          ),
        ),

        // 3. Top-left subtle curved shape extending beyond edge
        Positioned(
          top: -40,
          left: -40,
          child: Container(
            width: 190,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.elliptical(180, 160),
              ),
              gradient: RadialGradient(
                center: Alignment.topLeft,
                radius: 0.9,
                colors: [
                  (isDark ? const Color(0xFF4338CA) : const Color(0xFFE5DCFF))
                      .withValues(alpha: isDark ? 0.18 : 0.45),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // 4. Central soft purple ambient radial glow
        Positioned.fill(
          child: Align(
            alignment: Alignment.center,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  radius: 0.80,
                  colors: [
                    (isDark ? const Color(0xFF6C4DFF) : const Color(0xFFE5DCFF))
                        .withValues(alpha: isDark ? 0.14 : 0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // 5. Grounding bottom curved wave shape matching reference
        Positioned(
          bottom: -70,
          left: -20,
          right: -20,
          height: 220,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.elliptical(320, 90),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  (isDark ? const Color(0xFF1E1B4B) : const Color(0xFFF3EFFF))
                      .withValues(alpha: isDark ? 0.30 : 0.65),
                  (isDark ? const Color(0xFF2E1065) : const Color(0xFFE5DCFF))
                      .withValues(alpha: isDark ? 0.20 : 0.40),
                ],
              ),
            ),
          ),
        ),

        // 6. Foreground content
        Positioned.fill(child: child),
      ],
    );
  }
}

