import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CarPin extends StatelessWidget {
  final double angle; // in radians
  final Color carColor;
  final String? tierLabel;
  final bool isSelected;
  final double size;

  const CarPin({
    super.key,
    this.angle = 0.0,
    this.carColor = AppColors.primary,
    this.tierLabel,
    this.isSelected = false,
    this.size = 36.0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Pulse glow if selected
          if (isSelected)
            Container(
              width: size * 1.6,
              height: size * 1.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: carColor.withAlpha(50),
              ),
            ),
          // Car Body Shape
          Container(
            width: size * 0.7,
            height: size * 1.25,
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(size * 0.28),
              border: Border.all(
                color: isSelected ? carColor : Colors.white,
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(90),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Front windshield
                Positioned(
                  top: size * 0.22,
                  left: size * 0.1,
                  right: size * 0.1,
                  height: size * 0.2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: carColor.withAlpha(200),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                // Rear window
                Positioned(
                  bottom: size * 0.18,
                  left: size * 0.12,
                  right: size * 0.12,
                  height: size * 0.14,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Headlights
                Positioned(
                  top: 2,
                  left: 3,
                  child: Container(
                    width: 3,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF08A),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 3,
                  child: Container(
                    width: 3,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF08A),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Tier badge if provided
          if (tierLabel != null)
            Positioned(
              top: -14,
              child: Transform.rotate(
                angle: -angle, // Keep text upright
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: carColor,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(60),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Text(
                    tierLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
