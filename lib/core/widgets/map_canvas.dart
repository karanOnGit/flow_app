import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'car_pin.dart';

class MapCanvas extends StatefulWidget {
  final bool showRoute;
  final bool showPickupPin;
  final bool showDestinationPin;
  final bool showDriverCar;
  final double driverProgress; // 0.0 to 1.0 along the route
  final String? driverCarTier;
  final VoidCallback? onMapTap;
  final bool isInteractive;

  const MapCanvas({
    super.key,
    this.showRoute = true,
    this.showPickupPin = true,
    this.showDestinationPin = true,
    this.showDriverCar = true,
    this.driverProgress = 0.0,
    this.driverCarTier,
    this.onMapTap,
    this.isInteractive = false,
  });

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _trafficController;

  // Background idle cars
  final List<_BackgroundVehicle> _trafficCars = [
    _BackgroundVehicle(Offset(0.15, 0.25), 0.0, 0.0008, 0.0),
    _BackgroundVehicle(Offset(0.85, 0.65), math.pi, -0.0006, 0.0),
    _BackgroundVehicle(Offset(0.45, 0.15), math.pi / 2, 0.0007, math.pi / 2),
    _BackgroundVehicle(Offset(0.70, 0.85), -math.pi / 2, -0.0009, -math.pi / 2),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _trafficController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _trafficController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onMapTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseController, _trafficController]),
        builder: (context, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              final routePoints = _getRoutePoints(size);
              final (driverPos, driverAngle) = _getPointAlongPath(
                routePoints,
                widget.driverProgress.clamp(0.0, 1.0),
              );

              return Stack(
                children: [
                  // Vector Custom Painted Map Elements
                  CustomPaint(
                    size: size,
                    painter: _VectorMapPainter(
                      isDark: isDark,
                      showRoute: widget.showRoute,
                      pulseProgress: _pulseController.value,
                      routePoints: routePoints,
                      driverProgress: widget.driverProgress,
                    ),
                  ),

                  // Background Ambient Traffic Vehicles
                  ..._trafficCars.map((vehicle) {
                    final normalizedPos = vehicle.getCurrentPosition(_trafficController.value);
                    final px = normalizedPos.dx * size.width;
                    final py = normalizedPos.dy * size.height;

                    return Positioned(
                      left: px - 12,
                      top: py - 18,
                      child: Opacity(
                        opacity: 0.75,
                        child: CarPin(
                          angle: vehicle.angle,
                          size: 24,
                          carColor: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                        ),
                      ),
                    );
                  }),

                  // Active Driver Car Overlay (Interpolated)
                  if (widget.showDriverCar && routePoints.isNotEmpty)
                    Positioned(
                      left: driverPos.dx - 18,
                      top: driverPos.dy - 24,
                      child: CarPin(
                        angle: driverAngle,
                        size: 38,
                        isSelected: true,
                        tierLabel: widget.driverCarTier ?? 'FlowX',
                        carColor: AppColors.primary,
                      ),
                    ),

                  // Origin / Pickup Pin with Sonar Ripple
                  if (widget.showPickupPin && routePoints.isNotEmpty)
                    Positioned(
                      left: routePoints.first.dx - 28,
                      top: routePoints.first.dy - 28,
                      child: _PickupBeacon(
                        pulse: _pulseController.value,
                      ),
                    ),

                  // Destination Pin Badge
                  if (widget.showDestinationPin && routePoints.isNotEmpty)
                    Positioned(
                      left: routePoints.last.dx - 16,
                      top: routePoints.last.dy - 36,
                      child: _DestinationPin(),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<Offset> _getRoutePoints(Size size) {
    final w = size.width;
    final h = size.height;

    // A realistic curved route with multiple turns through the simulated city
    return [
      Offset(w * 0.28, h * 0.72), // Pickup: Near bottom-left
      Offset(w * 0.28, h * 0.54), // Up 1st Avenue
      Offset(w * 0.48, h * 0.54), // Right along Grand Blvd
      Offset(w * 0.48, h * 0.38), // Up Market Street
      Offset(w * 0.74, h * 0.38), // Right toward Downtown
      Offset(w * 0.74, h * 0.22), // Dropoff: Top-right tech hub
    ];
  }

  (Offset, double) _getPointAlongPath(List<Offset> points, double progress) {
    if (points.isEmpty) return (Offset.zero, 0.0);
    if (points.length == 1 || progress <= 0.0) {
      final angle = points.length > 1
          ? math.atan2(points[1].dy - points[0].dy, points[1].dx - points[0].dx) + math.pi / 2
          : 0.0;
      return (points[0], angle);
    }
    if (progress >= 1.0) {
      final lastIdx = points.length - 1;
      final angle = math.atan2(
            points[lastIdx].dy - points[lastIdx - 1].dy,
            points[lastIdx].dx - points[lastIdx - 1].dx,
          ) +
          math.pi / 2;
      return (points.last, angle);
    }

    // Calculate total path length
    double totalLength = 0;
    final lengths = <double>[];
    for (int i = 0; i < points.length - 1; i++) {
      final segLen = (points[i + 1] - points[i]).distance;
      lengths.add(segLen);
      totalLength += segLen;
    }

    double targetDist = progress * totalLength;
    double accumDist = 0;

    for (int i = 0; i < points.length - 1; i++) {
      final segLen = lengths[i];
      if (accumDist + segLen >= targetDist) {
        final segProgress = (targetDist - accumDist) / segLen;
        final currentPos = Offset.lerp(points[i], points[i + 1], segProgress)!;
        final angle = math.atan2(
              points[i + 1].dy - points[i].dy,
              points[i + 1].dx - points[i].dx,
            ) +
            math.pi / 2;
        return (currentPos, angle);
      }
      accumDist += segLen;
    }

    return (points.last, 0.0);
  }
}

class _BackgroundVehicle {
  final Offset start;
  final double angle;
  final double speed;
  final double dirAngle;

  _BackgroundVehicle(this.start, this.angle, this.speed, this.dirAngle);

  Offset getCurrentPosition(double tick) {
    final dist = (tick * 100 * speed) % 1.0;
    final dx = (start.dx + math.cos(dirAngle) * dist) % 1.0;
    final dy = (start.dy + math.sin(dirAngle) * dist) % 1.0;
    return Offset(dx < 0 ? dx + 1.0 : dx, dy < 0 ? dy + 1.0 : dy);
  }
}

class _VectorMapPainter extends CustomPainter {
  final bool isDark;
  final bool showRoute;
  final double pulseProgress;
  final List<Offset> routePoints;
  final double driverProgress;

  _VectorMapPainter({
    required this.isDark,
    required this.showRoute,
    required this.pulseProgress,
    required this.routePoints,
    required this.driverProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Base Terrain Fill
    final bgPaint = Paint()
      ..color = isDark ? AppColors.backgroundDark : const Color(0xFFF1F5F9);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // 2. Water Bodies (Curved River / Bay)
    final waterPaint = Paint()
      ..color = isDark ? AppColors.mapWaterDark : AppColors.mapWater
      ..style = PaintingStyle.fill;

    final riverPath = Path()
      ..moveTo(w * 0.82, 0)
      ..cubicTo(w * 0.75, h * 0.3, w * 0.95, h * 0.6, w * 0.88, h)
      ..lineTo(w, h)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(riverPath, waterPaint);

    // 3. Urban Parks / Green spaces
    final parkPaint = Paint()
      ..color = isDark ? AppColors.mapParkDark : AppColors.mapPark
      ..style = PaintingStyle.fill;

    final park1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.12, w * 0.26, h * 0.18),
      const Radius.circular(16),
    );
    canvas.drawRRect(park1, parkPaint);

    final park2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.54, h * 0.64, w * 0.28, h * 0.16),
      const Radius.circular(16),
    );
    canvas.drawRRect(park2, parkPaint);

    // 4. City Buildings / Blocks
    final buildingPaint = Paint()
      ..color = isDark ? AppColors.mapBuildingDark : AppColors.mapBuilding
      ..style = PaintingStyle.fill;

    final buildingBorderPaint = Paint()
      ..color = isDark ? const Color(0x15FFFFFF) : const Color(0x10000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final buildings = [
      Rect.fromLTWH(w * 0.06, h * 0.34, w * 0.18, h * 0.16),
      Rect.fromLTWH(w * 0.06, h * 0.54, w * 0.18, h * 0.14),
      Rect.fromLTWH(w * 0.06, h * 0.72, w * 0.18, h * 0.20),
      Rect.fromLTWH(w * 0.32, h * 0.12, w * 0.14, h * 0.22),
      Rect.fromLTWH(w * 0.32, h * 0.58, w * 0.14, h * 0.18),
      Rect.fromLTWH(w * 0.50, h * 0.12, w * 0.20, h * 0.22),
      Rect.fromLTWH(w * 0.52, h * 0.42, w * 0.18, h * 0.18),
      Rect.fromLTWH(w * 0.32, h * 0.80, w * 0.38, h * 0.12),
    ];

    for (final b in buildings) {
      final rrect = RRect.fromRectAndRadius(b, const Radius.circular(8));
      canvas.drawRRect(rrect, buildingPaint);
      canvas.drawRRect(rrect, buildingBorderPaint);
    }

    // 5. Street Network / Road Grid
    final roadPaint = Paint()
      ..color = isDark ? AppColors.mapRoadDark : AppColors.mapRoad
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round;

    final roadCenterLinePaint = Paint()
      ..color = isDark ? const Color(0x20FFFFFF) : const Color(0x40FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Major Vertical Arteries
    final roadPaths = <Path>[
      Path()..moveTo(w * 0.28, 0)..lineTo(w * 0.28, h),
      Path()..moveTo(w * 0.48, 0)..lineTo(w * 0.48, h),
      Path()..moveTo(w * 0.74, 0)..lineTo(w * 0.74, h),
      // Major Horizontal Arteries
      Path()..moveTo(0, h * 0.22)..lineTo(w * 0.82, h * 0.22),
      Path()..moveTo(0, h * 0.38)..lineTo(w * 0.86, h * 0.38),
      Path()..moveTo(0, h * 0.54)..lineTo(w * 0.90, h * 0.54),
      Path()..moveTo(0, h * 0.74)..lineTo(w * 0.88, h * 0.74),
    ];

    for (final p in roadPaths) {
      canvas.drawPath(p, roadPaint);
      canvas.drawPath(p, roadCenterLinePaint);
    }

    // 6. Active Polyline Route
    if (showRoute && routePoints.length >= 2) {
      final routePath = Path();
      routePath.moveTo(routePoints.first.dx, routePoints.first.dy);
      for (int i = 1; i < routePoints.length; i++) {
        routePath.lineTo(routePoints[i].dx, routePoints[i].dy);
      }

      // Route Outer Glow
      final glowPaint = Paint()
        ..color = AppColors.primary.withAlpha(60)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawPath(routePath, glowPaint);

      // Route Main Stroke
      final mainRoutePaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(routePath, mainRoutePaint);

      // Inner dynamic dash pulse along the route
      final dashPaint = Paint()
        ..color = Colors.white.withAlpha(200)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      // Dashed traveling dots
      final metrics = routePath.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final totalPathLen = metric.length;
        const dashLen = 10.0;
        const gapLen = 14.0;
        final offset = (pulseProgress * (dashLen + gapLen));

        double distance = offset;
        while (distance < totalPathLen) {
          final extract = metric.extractPath(distance, distance + dashLen);
          canvas.drawPath(extract, dashPaint);
          distance += dashLen + gapLen;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _VectorMapPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.showRoute != showRoute ||
        oldDelegate.pulseProgress != pulseProgress ||
        oldDelegate.driverProgress != driverProgress;
  }
}

class _PickupBeacon extends StatelessWidget {
  final double pulse;

  const _PickupBeacon({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer sonar expanding ring
          Transform.scale(
            scale: 1.0 + (pulse * 0.8),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withAlpha((120 * (1.0 - pulse)).toInt()),
              ),
            ),
          ),
          // Inner sonar ring
          Transform.scale(
            scale: 1.0 + (pulse * 0.4),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withAlpha((160 * (1.0 - pulse)).toInt()),
              ),
            ),
          ),
          // Center pickup marker dot
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
              border: Border.all(color: Colors.white, width: 3.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(80),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationPin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(90),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.flag_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
        // Pin pointer tip
        CustomPaint(
          size: const Size(10, 6),
          painter: _PinTipPainter(),
        ),
      ],
    );
  }
}

class _PinTipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
