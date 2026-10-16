import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Reusable authenticated/onboarding background widget featuring:
/// - Pure Flutter vector gradient and soft glowing decorative ambient shapes
/// - Zero external heavy image dependencies for 100% offline reliability
/// - Fully responsive across Android mobile phones and desktop Chrome web viewports
class AuthBackground extends StatelessWidget {
  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry padding;
  final bool isScrollable;
  final bool showDecorativeShapes;

  const AuthBackground({
    super.key,
    required this.child,
    this.appBar,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    this.isScrollable = true,
    this.showDecorativeShapes = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          // 1. Base Lavender-Purple Gradient Background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [
                          Color(0xFF0F0E1E),
                          Color(0xFF14132E),
                          Color(0xFF1B183E),
                        ]
                      : const [
                          Color(0xFFF5F3FF),
                          Color(0xFFFAF8FF),
                          Color(0xFFECE9FE),
                        ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // 2. Decorative Organic Ambient Shapes
          if (showDecorativeShapes) ...[
            // Top Right Radiant Purple Glow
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
                      (isDark ? const Color(0xFF6366F1) : const Color(0xFF818CF8))
                          .withValues(alpha: isDark ? 0.28 : 0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Top Left Lavender Accent
            Positioned(
              top: 100,
              left: -70,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark ? const Color(0xFF7C3AED) : const Color(0xFFC084FC))
                          .withValues(alpha: isDark ? 0.22 : 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Right Ambient Depth
            Positioned(
              bottom: -60,
              right: -40,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      (isDark ? const Color(0xFF4F46E5) : const Color(0xFF6366F1))
                          .withValues(alpha: isDark ? 0.20 : 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Floating Minimal Dots
            Positioned(
              top: 170,
              right: 32,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
            ),
            Positioned(
              top: 260,
              left: 28,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFA78BFA).withValues(alpha: 0.4),
                ),
              ),
            ),
          ],

          // 3. Responsive Content Body (Full-bleed on Mobile, Centered Phone Frame on Web)
          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWideScreen = constraints.maxWidth > 580;

                  Widget content = isScrollable
                      ? SingleChildScrollView(
                          padding: padding,
                          child: child,
                        )
                      : Padding(
                          padding: padding,
                          child: child,
                        );

                  if (isWideScreen) {
                    return Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 440),
                        margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                          border: Border.all(
                            color: isDark ? AppColors.cardBorderDark : AppColors.cardBorderLight,
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: content,
                        ),
                      ),
                    );
                  }

                  return content;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
