import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/primary_button.dart';

class ScheduleRideModal extends ConsumerStatefulWidget {
  const ScheduleRideModal({super.key});

  static Future<DateTime?> show(BuildContext context) {
    return showModalBottomSheet<DateTime>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const ScheduleRideModal(),
    );
  }

  @override
  ConsumerState<ScheduleRideModal> createState() => _ScheduleRideModalState();
}

class _ScheduleRideModalState extends ConsumerState<ScheduleRideModal> {
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String _selectedTier = 'Flow Green';
  final _destinationController = TextEditingController(text: 'San Francisco International Airport (SFO)');
  bool _isScheduling = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now().add(const Duration(minutes: 30));
    _selectedDate = DateTime(now.year, now.month, now.day);
    _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  DateTime get _fullScheduledDateTime {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00A5CF),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00A5CF),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _handleScheduleRide() async {
    setState(() => _isScheduling = true);

    final rideState = ref.read(rideControllerProvider);
    final repo = ref.read(flowRepositoryProvider);

    final scheduledTrip = await repo.scheduleTripRecord(
      pickup: rideState.pickupAddress,
      destination: _destinationController.text.trim().isNotEmpty
          ? _destinationController.text.trim()
          : 'SFO Airport, San Francisco',
      scheduledDateTime: _fullScheduledDateTime,
      amount: 28.50,
      tierName: _selectedTier,
    );

    // Refresh trips history
    ref.invalidate(tripsHistoryProvider);

    if (mounted) {
      setState(() => _isScheduling = false);
      Navigator.pop(context, _fullScheduledDateTime);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Ride Scheduled for ${DateFormat('EEE, MMM d • h:mm a').format(scheduledTrip.dateTime)}!',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'View Activity',
            textColor: const Color(0xFF00A5CF),
            onPressed: () => context.go('/trips'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rideState = ref.watch(rideControllerProvider);
    final scheduledDateFormatted = DateFormat('EEE, MMM d, yyyy').format(_selectedDate);
    final scheduledTimeFormatted = _selectedTime.format(context);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 40),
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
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
            const SizedBox(height: 16),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Schedule a Ride',
                      style: AppTypography.titleLarge(
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Reserve zero-emission EV in advance',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Pick Date & Pick Time Row
            Row(
              children: [
                // Date Picker Card
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF00A5CF).withAlpha(100),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.calendar_month_rounded, size: 16, color: Color(0xFF00A5CF)),
                              SizedBox(width: 6),
                              Text(
                                'Pickup Date',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF00A5CF),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            scheduledDateFormatted,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Time Picker Card
                Expanded(
                  child: GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF00A5CF).withAlpha(100),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.access_time_rounded, size: 16, color: Color(0xFF00A5CF)),
                              SizedBox(width: 6),
                              Text(
                                'Pickup Time',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF00A5CF),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            scheduledTimeFormatted,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Pickup & Destination Summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.circle, color: Color(0xFF00A5CF), size: 12),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'From: ${rideState.pickupAddress}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Divider(indent: 20),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFF0F172A), size: 14),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _destinationController,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Enter destination for schedule',
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Tier selector
            Text(
              'Select EV Ride Tier',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _TierChip(
                  label: 'Flow Green',
                  price: '\$28.50',
                  isSelected: _selectedTier == 'Flow Green',
                  onTap: () => setState(() => _selectedTier = 'Flow Green'),
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _TierChip(
                  label: 'Flow Comfort',
                  price: '\$34.00',
                  isSelected: _selectedTier == 'Flow Comfort',
                  onTap: () => setState(() => _selectedTier = 'Flow Comfort'),
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _TierChip(
                  label: 'Flow Black',
                  price: '\$48.00',
                  isSelected: _selectedTier == 'Flow Black',
                  onTap: () => setState(() => _selectedTier = 'Flow Black'),
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Confirm Schedule CTA
            PrimaryButton(
              text: 'Confirm Scheduled Ride',
              isLoading: _isScheduling,
              trailingIcon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
              onPressed: _handleScheduleRide,
            ),
          ],
        ),
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  final String label;
  final String price;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _TierChip({
    required this.label,
    required this.price,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF00A5CF)
                : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? const Color(0xFF00A5CF) : (isDark ? AppColors.borderDark : AppColors.border),
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : (isDark ? Colors.white70 : AppColors.textPrimary),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                price,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: isSelected ? Colors.white : const Color(0xFF00A5CF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
