import 'package:flutter/material.dart';

/// Pure Flutter vector desk illustration matching Screen 1 in `my-reminder-app-design.png`:
/// - Potted plant with fresh green leaves
/// - Stack of colorful books (yellow, blue, indigo)
/// - Steaming coffee mug with curved handle
/// - Modern desk surface base
class DeskIllustration extends StatelessWidget {
  final double scale;

  const DeskIllustration({
    super.key,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260 * scale,
      height: 140 * scale,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // 1. Desk Surface Base
          Positioned(
            bottom: 6 * scale,
            left: 10 * scale,
            right: 10 * scale,
            child: Container(
              height: 10 * scale,
              decoration: BoxDecoration(
                color: const Color(0xFFC7D2FE).withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(5 * scale),
              ),
            ),
          ),

          // 2. Potted Plant (Left)
          Positioned(
            left: 24 * scale,
            bottom: 14 * scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Leaves
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.rotate(
                      angle: -0.35,
                      child: Container(
                        width: 14 * scale,
                        height: 28 * scale,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16 * scale),
                            bottomRight: Radius.circular(16 * scale),
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, -6 * scale),
                      child: Container(
                        width: 16 * scale,
                        height: 32 * scale,
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(18 * scale),
                            bottomLeft: Radius.circular(18 * scale),
                          ),
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: 0.35,
                      child: Container(
                        width: 14 * scale,
                        height: 28 * scale,
                        decoration: BoxDecoration(
                          color: const Color(0xFF34D399),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(16 * scale),
                            bottomLeft: Radius.circular(16 * scale),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2 * scale),
                // Plant Pot
                Container(
                  width: 38 * scale,
                  height: 32 * scale,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D9488), Color(0xFF047857)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(10 * scale),
                      bottomRight: Radius.circular(10 * scale),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Stack of 3 Books (Center)
          Positioned(
            left: 88 * scale,
            bottom: 16 * scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Book 3 (Top - Golden Yellow)
                Container(
                  width: 76 * scale,
                  height: 12 * scale,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(4 * scale),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 3,
                        offset: Offset(0, 1 * scale),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 3 * scale),
                // Book 2 (Middle - Sky Blue)
                Container(
                  width: 86 * scale,
                  height: 14 * scale,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(4 * scale),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 3,
                        offset: Offset(0, 1 * scale),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 3 * scale),
                // Book 1 (Bottom - Royal Indigo)
                Container(
                  width: 96 * scale,
                  height: 16 * scale,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4338CA),
                    borderRadius: BorderRadius.circular(4 * scale),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: Offset(0, 2 * scale),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 4. Steaming Mug (Right)
          Positioned(
            right: 28 * scale,
            bottom: 16 * scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Steam Waves
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSteamLine(14 * scale, 0.4),
                    SizedBox(width: 4 * scale),
                    _buildSteamLine(18 * scale, 0.6),
                    SizedBox(width: 4 * scale),
                    _buildSteamLine(12 * scale, 0.4),
                  ],
                ),
                SizedBox(height: 4 * scale),
                // Mug & Handle
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 32 * scale,
                      height: 36 * scale,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(10 * scale),
                          bottomRight: Radius.circular(10 * scale),
                          topLeft: Radius.circular(3 * scale),
                          topRight: Radius.circular(3 * scale),
                        ),
                      ),
                    ),
                    Container(
                      width: 10 * scale,
                      height: 20 * scale,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF6366F1),
                          width: 3 * scale,
                        ),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(10 * scale),
                          bottomRight: Radius.circular(10 * scale),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSteamLine(double height, double opacity) {
    return Container(
      width: 2.5 * scale,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF818CF8).withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(2 * scale),
      ),
    );
  }
}
