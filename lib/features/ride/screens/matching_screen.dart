import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/osm_map_view.dart';
import '../controllers/ride_controller.dart';

class MatchingScreen extends ConsumerStatefulWidget {
  const MatchingScreen({super.key});

  @override
  ConsumerState<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends ConsumerState<MatchingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  Timer? _matchingTimer;
  Timer? _stepTimer;
  int _currentStepIndex = 0;

  final List<String> _steps = [
    'Scanning nearby high-rated drivers...',
    'Optimizing fastest zero-emission route...',
    'Driver found! Dispatching Marcus Vance...',
  ];

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Step progress timer
    _stepTimer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (_currentStepIndex < _steps.length - 1) {
        setState(() => _currentStepIndex++);
      } else {
        timer.cancel();
      }
    });

    // 2.8-second auto redirect to /tracking
    _matchingTimer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) {
        ref.read(rideControllerProvider.notifier).setStatus(RideBookingStatus.tracking);
        context.go('/tracking');
      }
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    _matchingTimer?.cancel();
    _stepTimer?.cancel();
    super.dispose();
  }

  void _handleCancel() {
    _matchingTimer?.cancel();
    _stepTimer?.cancel();
    ref.read(rideControllerProvider.notifier).setStatus(RideBookingStatus.idle);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rideState = ref.watch(rideControllerProvider);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Live OpenStreetMap Background with OSRM Route
          Positioned.fill(
            child: OsmMapView(
              center: rideState.pickupCoordinates,
              pickupLocation: rideState.pickupCoordinates,
              destinationLocation: rideState.destinationCoordinates,
              routePoints: rideState.routeCoordinates,
              initialZoom: 13.8,
              isInteractive: false,
            ),
          ),

          // 2. Animated Radar Scanner Overlay
          Center(
            child: AnimatedBuilder(
              animation: _radarController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(280, 280),
                  painter: _RadarWavePainter(
                    progress: _radarController.value,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),

          // Center Radar Beacon Icon
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(120),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.radar_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),

          // 3. Top Status Indicator
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark.withAlpha(240) : Colors.white.withAlpha(240),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.border,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(20),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Connecting to Flow Network...',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. Bottom Dispatch Card with Step Progress
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 90 : 25),
                    blurRadius: 30,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Finding your ride',
                    style: AppTypography.titleLarge(
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _steps[_currentStepIndex],
                      key: ValueKey<int>(_currentStepIndex),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Linear Step Progress Indicators
                  Row(
                    children: List.generate(3, (index) {
                      final isPassed = index <= _currentStepIndex;
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(
                            right: index < 2 ? 8 : 0,
                          ),
                          decoration: BoxDecoration(
                            color: isPassed
                                ? AppColors.primary
                                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Selected Tier Summary
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.electric_car_rounded, color: AppColors.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              rideState.selectedTier?.name ?? 'FlowX',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${rideState.calculatedTotal.toStringAsFixed(2)}',
                          style: AppTypography.fareNumber(
                            fontSize: 16,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Cancel Ride Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _handleCancel,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isDark ? AppColors.borderDark : AppColors.border,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Cancel Search',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarWavePainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _RadarWavePainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (int i = 0; i < 3; i++) {
      final waveProgress = (progress + (i * 0.33)) % 1.0;
      final radius = waveProgress * maxRadius;
      final alpha = ((1.0 - waveProgress) * 160).toInt();

      final paint = Paint()
        ..color = AppColors.primary.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarWavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
