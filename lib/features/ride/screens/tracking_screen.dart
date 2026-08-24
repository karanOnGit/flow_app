import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/osm_map_view.dart';
import '../controllers/ride_controller.dart';

class TrackingScreen extends ConsumerStatefulWidget {
  const TrackingScreen({super.key});

  @override
  ConsumerState<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends ConsumerState<TrackingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    // 16-second trip simulation across the actual road coordinates
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );

    _progressController.addListener(() {
      ref.read(rideControllerProvider.notifier).updateDriverProgress(_progressController.value);
    });

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _handleTripCompletion();
      }
    });

    _progressController.forward();
  }

  void _handleTripCompletion() {
    ref.read(rideControllerProvider.notifier).setStatus(RideBookingStatus.completed);
    context.go('/receipt');
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _showSafetyModal(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  'Safety Toolkit',
                  style: AppTypography.titleLarge(
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SafetyActionTile(
              icon: Icons.share_location_rounded,
              title: 'Share Trip Status',
              subtitle: 'Send live tracking link with trusted contacts',
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Trip link copied to clipboard!')),
                );
              },
              isDark: isDark,
            ),
            _SafetyActionTile(
              icon: Icons.mic_rounded,
              title: 'Audio Recording',
              subtitle: 'Encrypted ride audio recorded for your protection',
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Audio recording is active for this trip.')),
                );
              },
              isDark: isDark,
            ),
            _SafetyActionTile(
              icon: Icons.emergency_rounded,
              title: 'Emergency Assistance (911)',
              subtitle: 'Direct line to emergency responders with GPS',
              iconColor: AppColors.error,
              onTap: () => Navigator.pop(ctx),
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel this ride?'),
        content: const Text('Driver Marcus is already en route. No cancellation fee applies within the first 2 minutes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Ride'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(rideControllerProvider.notifier).resetRide();
              context.go('/home');
            },
            child: const Text('Cancel Ride', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rideState = ref.watch(rideControllerProvider);
    final driver = rideState.driver;

    return Scaffold(
      body: Stack(
        children: [
          // 1. Live OpenStreetMap Map with Interpolating Car Pin on Real Road Network
          AnimatedBuilder(
            animation: _progressController,
            builder: (context, _) {
              return Positioned.fill(
                child: OsmMapView(
                  center: rideState.pickupCoordinates,
                  pickupLocation: rideState.pickupCoordinates,
                  destinationLocation: rideState.destinationCoordinates,
                  routePoints: rideState.routeCoordinates,
                  driverProgress: _progressController.value,
                  showDriverCar: true,
                  driverCarTier: rideState.selectedTier?.name,
                  initialZoom: 14.2,
                  isInteractive: true,
                ),
              );
            },
          ),

          // 2. Top Header with ETA Badge & Safety Tool
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ETA Chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _progressController.value < 0.9
                                ? 'Arriving in ${((1.0 - _progressController.value) * (rideState.etaMinutes)).ceil()} min'
                                : 'Arriving at destination...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Fast Forward Demo & Safety Shield
                    Row(
                      children: [
                        // Fast forward demo bypass button
                        GestureDetector(
                          onTap: () {
                            _progressController.animateTo(1.0, duration: const Duration(milliseconds: 600));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withAlpha(60),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.fast_forward_rounded, color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'Arrive',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showSafetyModal(context, isDark),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.surfaceDark.withAlpha(240) : Colors.white.withAlpha(240),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? AppColors.borderDark : AppColors.border,
                              ),
                            ),
                            child: const Icon(
                              Icons.shield_outlined,
                              color: AppColors.primary,
                              size: 20,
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

          // 3. Driver & Ride Info Bottom Sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                  // Progress indicator bar
                  AnimatedBuilder(
                    animation: _progressController,
                    builder: (context, child) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _progressController.value,
                          backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          minHeight: 4,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Driver Details Row
                  Row(
                    children: [
                      // Driver Avatar
                      Stack(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryLight,
                              border: Border.all(color: AppColors.primary, width: 2),
                            ),
                            child: const Icon(Icons.person, size: 36, color: AppColors.primary),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: Colors.amber, size: 10),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${driver?.rating ?? 4.97}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),

                      // Driver Name & Car Model
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driver?.name ?? 'Marcus Vance',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${driver?.carModel ?? "Tesla Model 3"} • ${driver?.carColor ?? "Midnight Silver"}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // License Plate Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDark ? AppColors.borderDark : const Color(0xFFCBD5E1),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          driver?.carPlate ?? 'FLOW-982',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick Action Buttons (Call, Message, Share, Cancel)
                  Row(
                    children: [
                      _ActionButton(
                        icon: Icons.phone_rounded,
                        label: 'Call',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Calling driver Marcus Vance...')),
                          );
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(width: 10),
                      _ActionButton(
                        icon: Icons.chat_bubble_rounded,
                        label: 'Message',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Opening chat with driver...')),
                          );
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(width: 10),
                      _ActionButton(
                        icon: Icons.share_rounded,
                        label: 'Share',
                        onTap: () => _showSafetyModal(context, isDark),
                        isDark: isDark,
                      ),
                      const SizedBox(width: 10),
                      _ActionButton(
                        icon: Icons.close_rounded,
                        label: 'Cancel',
                        iconColor: AppColors.error,
                        onTap: () => _showCancelDialog(context),
                        isDark: isDark,
                      ),
                    ],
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.iconColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: iconColor ?? (isDark ? Colors.white : AppColors.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: iconColor ?? (isDark ? Colors.white70 : AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;
  final VoidCallback onTap;
  final bool isDark;

  const _SafetyActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.primary).withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
