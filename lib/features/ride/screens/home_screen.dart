import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/flow_logo.dart';
import '../../../core/widgets/osm_map_view.dart';
import '../../../data/models/place_model.dart';
import '../widgets/place_search_modal.dart';
import '../widgets/schedule_ride_modal.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _scheduledDateTime;

  Future<void> _handleScheduleClick() async {
    final picked = await ScheduleRideModal.show(context);
    if (picked != null) {
      setState(() {
        _scheduledDateTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final savedPlacesAsync = ref.watch(savedPlacesProvider);
    final rideState = ref.watch(rideControllerProvider);
    final rideController = ref.read(rideControllerProvider.notifier);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Free OpenStreetMap Tile Engine (Background Layer)
          Positioned.fill(
            child: OsmMapView(
              center: rideState.pickupCoordinates,
              pickupLocation: rideState.pickupCoordinates,
              initialZoom: 15.0,
              isInteractive: true,
              showFloatingGpsButton: false, // Positioned customly above the "From" box
              onRecenterTap: () => rideController.initGpsLocation(),
            ),
          ),

          // 2. Top Header with Brand Badge, Safety Shield, and Theme Toggle
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Flow Brand Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark.withAlpha(230) : Colors.white.withAlpha(230),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: isDark ? AppColors.borderDark : AppColors.border,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(isDark ? 40 : 10),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: FlowLogo(
                        size: 24,
                        showText: true,
                        fontSize: 16,
                        textColor: isDark ? Colors.white : const Color(0xFF00A5CF),
                      ),
                    ),

                    // Actions (Theme toggle & Safety)
                    Row(
                      children: [
                        // Safety Shield
                        GestureDetector(
                          onTap: () => context.push('/help'),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.surfaceDark.withAlpha(230) : Colors.white.withAlpha(230),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? AppColors.borderDark : AppColors.border,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(15),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.shield_outlined,
                              size: 20,
                              color: Color(0xFF00A5CF),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Dark mode toggle button
                        GestureDetector(
                          onTap: () => ref.read(themeModeProvider.notifier).toggleTheme(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.surfaceDark.withAlpha(230) : Colors.white.withAlpha(230),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? AppColors.borderDark : AppColors.border,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(15),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Icon(
                              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                              size: 20,
                              color: isDark ? Colors.amber : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Floating GPS Button (Floating directly above the "From" input box on bottom right)
          Positioned(
            right: 20,
            bottom: 515,
            child: GestureDetector(
              onTap: () async {
                await rideController.initGpsLocation();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('GPS Refreshed: ${rideState.pickupAddress}'),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark.withAlpha(245) : Colors.white.withAlpha(245),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.border,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(isDark ? 80 : 25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  color: Color(0xFF00A5CF),
                  size: 24,
                ),
              ),
            ),
          ),

          // 4. Bottom Floating Sheet (From Pickup + Search Destination + Services + Saved Places)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 90 : 20),
                    blurRadius: 30,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle indicator
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.borderDark : AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Route Location Inputs Container (From Pickup + Destination)
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppColors.borderDark : AppColors.border,
                        width: 1.2,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Column(
                      children: [
                        // A. FROM (Pickup Location Input Box)
                        GestureDetector(
                          onTap: () async {
                            await rideController.initGpsLocation();
                            if (!context.mounted) return;
                            PlaceSearchModal.show(context);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00A5CF).withAlpha(30),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF00A5CF), width: 2),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF00A5CF),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'From (Current Pickup)',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        rideState.pickupAddress,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: isDark ? Colors.white : AppColors.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.surfaceDark : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.gps_fixed_rounded, size: 12, color: Color(0xFF00A5CF)),
                                      SizedBox(width: 4),
                                      Text(
                                        'GPS',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF00A5CF),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Divider with connected dots
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const SizedBox(width: 10),
                              Container(width: 2, height: 14, color: const Color(0xFF00A5CF).withAlpha(120)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // B. TO (Search Destination Input Box)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => PlaceSearchModal.show(context),
                                  behavior: HitTestBehavior.opaque,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F172A),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.flag_rounded,
                                          color: Colors.white,
                                          size: 13,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Search destination',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: isDark ? Colors.white70 : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Now / Calendar Schedule Pill
                              GestureDetector(
                                onTap: _handleScheduleClick,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _scheduledDateTime != null
                                        ? const Color(0xFF00A5CF)
                                        : (isDark ? AppColors.surfaceDark : Colors.white),
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withAlpha(10),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        _scheduledDateTime != null
                                            ? Icons.calendar_month_rounded
                                            : Icons.schedule_rounded,
                                        size: 14,
                                        color: _scheduledDateTime != null ? Colors.white : const Color(0xFF00A5CF),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _scheduledDateTime != null
                                            ? DateFormat('h:mm a').format(_scheduledDateTime!)
                                            : 'Now',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: _scheduledDateTime != null
                                              ? Colors.white
                                              : (isDark ? Colors.white : AppColors.textPrimary),
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        size: 16,
                                        color: _scheduledDateTime != null ? Colors.white : Colors.grey,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Service Tiles
                  Row(
                    children: [
                      Expanded(
                        child: _ServiceTile(
                          icon: Icons.directions_car_rounded,
                          label: 'Ride',
                          badge: 'Popular',
                          isSelected: true,
                          onTap: () => PlaceSearchModal.show(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ServiceTile(
                          icon: Icons.electric_car_rounded,
                          label: 'EV Green',
                          badge: 'Zero CO₂',
                          badgeColor: AppColors.success,
                          onTap: () => PlaceSearchModal.show(context),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ServiceTile(
                          icon: Icons.calendar_today_rounded,
                          label: 'Reserve',
                          onTap: _handleScheduleClick,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ServiceTile(
                          icon: Icons.local_shipping_outlined,
                          label: 'Courier',
                          onTap: () => PlaceSearchModal.show(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Saved Places List
                  Text(
                    'Saved Places',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 10),

                  savedPlacesAsync.when(
                    data: (places) {
                      return Column(
                        children: places.take(3).map((place) {
                          return _SavedPlaceRow(
                            place: place,
                            isDark: isDark,
                            onTap: () {
                              rideController.setDestination(place);
                              context.push('/ride');
                            },
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    error: (_, _) => const SizedBox(),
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

class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final Color? badgeColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.icon,
    required this.label,
    this.badge,
    this.badgeColor,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                height: 64,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF00A5CF)
                      : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF00A5CF).withAlpha(80),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : AppColors.textPrimary),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: -6,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor ?? AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? AppColors.surfaceDark : Colors.white,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedPlaceRow extends StatelessWidget {
  final SavedPlace place;
  final bool isDark;
  final VoidCallback onTap;

  const _SavedPlaceRow({
    required this.place,
    required this.isDark,
    required this.onTap,
  });

  IconData _getIcon() {
    switch (place.category) {
      case 'home':
        return Icons.home_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'gym':
        return Icons.fitness_center_rounded;
      case 'airport':
        return Icons.flight_takeoff_rounded;
      case 'cafe':
        return Icons.local_cafe_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Icon(_getIcon(), size: 18, color: const Color(0xFF00A5CF)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    place.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${place.etaMinutes} min',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00A5CF),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
