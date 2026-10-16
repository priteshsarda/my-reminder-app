import 'package:flutter/material.dart';

/// App Bell Logo Squircle badge matching the approved design reference
/// (Screens 1 & 3 in `my-reminder-app-design.png`).
class AppLogoBadge extends StatelessWidget {
  final double size;
  final double iconSize;

  const AppLogoBadge({
    super.key,
    this.size = 80,
    this.iconSize = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6366F1), // Vibrant Indigo
            Color(0xFF7C3AED), // Royal Purple
            Color(0xFF4F46E5), // Deep Accent
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28), // Modern squircle
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.38),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.notifications_rounded,
              size: iconSize,
              color: Colors.white,
            ),
            // Subtle golden clapper highlight
            Positioned(
              bottom: iconSize * 0.16,
              child: Container(
                width: iconSize * 0.16,
                height: iconSize * 0.16,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFB020),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
