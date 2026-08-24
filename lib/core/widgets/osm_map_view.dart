import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';
import 'car_pin.dart';

class OsmMapView extends StatefulWidget {
  final LatLng center;
  final double initialZoom;
  final LatLng? pickupLocation;
  final LatLng? destinationLocation;
  final List<LatLng> routePoints;
  final double driverProgress; // 0.0 to 1.0 along the routePoints
  final String? driverCarTier;
  final bool showDriverCar;
  final bool isInteractive;
  final bool showFloatingGpsButton;
  final VoidCallback? onRecenterTap;

  const OsmMapView({
    super.key,
    required this.center,
    this.initialZoom = 14.5,
    this.pickupLocation,
    this.destinationLocation,
    this.routePoints = const [],
    this.driverProgress = 0.0,
    this.driverCarTier,
    this.showDriverCar = false,
    this.isInteractive = true,
    this.showFloatingGpsButton = false,
    this.onRecenterTap,
  });

  @override
  State<OsmMapView> createState() => _OsmMapViewState();
}

class _OsmMapViewState extends State<OsmMapView> with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _sonarController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _sonarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant OsmMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.routePoints.isNotEmpty &&
        (oldWidget.routePoints.isEmpty ||
            widget.routePoints.length != oldWidget.routePoints.length ||
            widget.routePoints.first != oldWidget.routePoints.first ||
            widget.routePoints.last != oldWidget.routePoints.last)) {
      _fitRouteBounds();
    } else if (widget.pickupLocation != null &&
        (oldWidget.pickupLocation == null ||
            widget.pickupLocation!.latitude != oldWidget.pickupLocation!.latitude ||
            widget.pickupLocation!.longitude != oldWidget.pickupLocation!.longitude)) {
      try {
        _mapController.move(widget.pickupLocation!, widget.initialZoom);
      } catch (_) {}
    } else if (widget.center.latitude != oldWidget.center.latitude ||
        widget.center.longitude != oldWidget.center.longitude) {
      try {
        _mapController.move(widget.center, widget.initialZoom);
      } catch (_) {}
    }
  }

  void _fitRouteBounds() {
    if (widget.routePoints.isEmpty) return;
    try {
      final bounds = LatLngBounds.fromPoints(widget.routePoints);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 80),
        ),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _sonarController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  (LatLng, double) _getPointAlongPolyline(List<LatLng> points, double progress) {
    if (points.isEmpty) return (widget.center, 0.0);
    if (points.length == 1 || progress <= 0.0) {
      final angle = points.length > 1
          ? math.atan2(
              points[1].latitude - points[0].latitude,
              points[1].longitude - points[0].longitude,
            ) +
            math.pi / 2
          : 0.0;
      return (points[0], angle);
    }
    if (progress >= 1.0) {
      final lastIdx = points.length - 1;
      final angle = math.atan2(
            points[lastIdx].latitude - points[lastIdx - 1].latitude,
            points[lastIdx].longitude - points[lastIdx - 1].longitude,
          ) +
          math.pi / 2;
      return (points.last, angle);
    }

    const distanceCalc = Distance();
    double totalDistance = 0;
    final distances = <double>[];

    for (int i = 0; i < points.length - 1; i++) {
      final dist = distanceCalc.as(LengthUnit.Meter, points[i], points[i + 1]);
      distances.add(dist);
      totalDistance += dist;
    }

    if (totalDistance == 0) return (points.first, 0.0);

    final targetDist = progress * totalDistance;
    double accumulated = 0;

    for (int i = 0; i < points.length - 1; i++) {
      final segDist = distances[i];
      if (accumulated + segDist >= targetDist) {
        final segT = segDist == 0 ? 0.0 : (targetDist - accumulated) / segDist;
        final lat = points[i].latitude + (points[i + 1].latitude - points[i].latitude) * segT;
        final lng = points[i].longitude + (points[i + 1].longitude - points[i].longitude) * segT;
        final angle = math.atan2(
              points[i + 1].latitude - points[i].latitude,
              points[i + 1].longitude - points[i].longitude,
            ) +
            math.pi / 2;
        return (LatLng(lat, lng), angle);
      }
      accumulated += segDist;
    }

    return (points.last, 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (carPos, carAngle) = _getPointAlongPolyline(
      widget.routePoints,
      widget.driverProgress.clamp(0.0, 1.0),
    );

    // Free, high-performance OpenStreetMap CartoDB / OSM tiles with subdomains
    final tileUrl = isDark
        ? 'https://{s}.basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}@2x.png'
        : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png';

    return Container(
      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
      child: Stack(
        children: [
          // Underlying Vector City Grid Fallback
          Positioned.fill(
            child: CustomPaint(
              painter: _MapGridBackgroundPainter(isDark: isDark),
            ),
          ),

          // Free OpenStreetMap Interactive View
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.center,
              initialZoom: widget.initialZoom,
              interactionOptions: InteractionOptions(
                flags: widget.isInteractive ? InteractiveFlag.all : InteractiveFlag.none,
              ),
            ),
            children: [
              // 1. Free OpenStreetMap Raster Tile Layer
              TileLayer(
                urlTemplate: tileUrl,
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.flow.app',
                maxZoom: 19,
                fallbackUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                tileBuilder: (context, tileWidget, tile) {
                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: tileWidget,
                  );
                },
              ),

              // 2. Real Road Polyline Layer (OSRM driving route)
              if (widget.routePoints.isNotEmpty) ...[
                // Outer Route Glow
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: widget.routePoints,
                      strokeWidth: 12.0,
                      color: AppColors.primary.withAlpha(80),
                    ),
                  ],
                ),
                // Main Solid Route Stroke
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: widget.routePoints,
                      strokeWidth: 5.0,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],

              // 3. Markers Layer (Pickup, Destination & Animated Car)
              MarkerLayer(
                markers: [
                  // Pickup Marker with Sonar Ripple
                  if (widget.pickupLocation != null)
                    Marker(
                      point: widget.pickupLocation!,
                      width: 48,
                      height: 48,
                      child: AnimatedBuilder(
                        animation: _sonarController,
                        builder: (context, _) => _OsmPickupSonar(
                          pulse: _sonarController.value,
                        ),
                      ),
                    ),

                  // Destination Pin Marker
                  if (widget.destinationLocation != null)
                    Marker(
                      point: widget.destinationLocation!,
                      width: 36,
                      height: 42,
                      alignment: Alignment.topCenter,
                      child: _OsmDestinationMarker(),
                    ),

                  // Live Driver Vehicle Pin
                  if (widget.showDriverCar && widget.routePoints.isNotEmpty)
                    Marker(
                      point: carPos,
                      width: 44,
                      height: 44,
                      child: CarPin(
                        angle: carAngle,
                        size: 34,
                        isSelected: true,
                        tierLabel: widget.driverCarTier ?? 'FlowX',
                        carColor: AppColors.primary,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Floating "Recenter on GPS" Button
          if (widget.showFloatingGpsButton)
            Positioned(
              right: 16,
              top: 80,
              child: GestureDetector(
                onTap: () {
                  _mapController.move(widget.pickupLocation ?? widget.center, 15.5);
                  widget.onRecenterTap?.call();
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark.withAlpha(240) : Colors.white.withAlpha(240),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.border,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(30),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.my_location_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapGridBackgroundPainter extends CustomPainter {
  final bool isDark;

  _MapGridBackgroundPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final linePaint = Paint()
      ..color = (isDark ? const Color(0xFF1E293B) : const Color(0xFFCBD5E1)).withAlpha(80)
      ..strokeWidth = 1.0;

    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridBackgroundPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _OsmPickupSonar extends StatelessWidget {
  final double pulse;

  const _OsmPickupSonar({required this.pulse});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.scale(
          scale: 1.0 + (pulse * 0.7),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withAlpha((110 * (1.0 - pulse)).toInt()),
            ),
          ),
        ),
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(70),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OsmDestinationMarker extends StatelessWidget {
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
            size: 15,
          ),
        ),
        Container(
          width: 2,
          height: 8,
          color: const Color(0xFF0F172A),
        ),
      ],
    );
  }
}
