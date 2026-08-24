import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/flow_logo.dart';
import '../../../core/widgets/primary_button.dart';

class RidePaymentQrScreen extends ConsumerStatefulWidget {
  const RidePaymentQrScreen({super.key});

  @override
  ConsumerState<RidePaymentQrScreen> createState() => _RidePaymentQrScreenState();
}

class _RidePaymentQrScreenState extends ConsumerState<RidePaymentQrScreen>
    with SingleTickerProviderStateMixin {
  int _secondsLeft = 10;
  Timer? _countdownTimer;
  bool _isPaymentReceived = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    _start10SecondTimer();
  }

  void _start10SecondTimer() {
    _countdownTimer?.cancel();
    _secondsLeft = 10;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        _triggerPaymentSuccess();
      }
    });
  }

  void _triggerPaymentSuccess() {
    _countdownTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _isPaymentReceived = true;
    });
    _animController.forward();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rideState = ref.watch(rideControllerProvider);
    final rideController = ref.read(rideControllerProvider.notifier);
    final driver = rideState.driver;
    final fare = rideState.grandTotalWithTip > 0 ? rideState.grandTotalWithTip : 24.50;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: FlowLogo(
          size: 24,
          showText: true,
          fontSize: 16,
          textColor: isDark ? Colors.white : const Color(0xFF00A5CF),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () {
              rideController.completeRide();
              rideController.resetRide();
              context.go('/home');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: _isPaymentReceived
                ? _buildPaymentReceivedView(context, isDark, fare, rideController)
                : _buildQrPaymentView(context, isDark, fare, driver),
          ),
        ),
      ),
    );
  }

  // 1. QR Code Requesting Payment View
  Widget _buildQrPaymentView(BuildContext context, bool isDark, double fare, dynamic driver) {
    return Column(
      key: const ValueKey('qr_view'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Driver header summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 40 : 10),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    'JD',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver?.name ?? 'Jordan Hayes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${driver?.carModel ?? "Tesla Model 3"} • ${driver?.carPlate ?? "7FLW928"}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Fare Due',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                  Text(
                    '\$${fare.toStringAsFixed(2)}',
                    style: AppTypography.fareNumber(fontSize: 20, color: isDark ? Colors.white : AppColors.textPrimary),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // QR Code Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00A5CF).withAlpha(40),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Scan QR to Pay Driver',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Instant EV QR Settlement',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 20),

              // Vector QR Code with Flow Logo in Center
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
                    ),
                    child: CustomPaint(
                      painter: _FlowQrCodePainter(),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(40),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const FlowLogo.emblemOnly(size: 36),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                'Amount: \$${fare.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF00A5CF),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Live 10s Timer Indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: _secondsLeft / 10.0,
                      strokeWidth: 3,
                      backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00A5CF)),
                    ),
                    Text(
                      '$_secondsLeft',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Awaiting payment clearance...',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Auto-verifying in ${_secondsLeft}s',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _triggerPaymentSuccess,
                child: const Text(
                  'Skip',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF00A5CF)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 2. Payment Received Success View
  Widget _buildPaymentReceivedView(BuildContext context, bool isDark, double fare, dynamic rideController) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Column(
        key: const ValueKey('received_view'),
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Glowing Green Checkmark Emblem
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF059669)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withAlpha(120),
                  blurRadius: 36,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 56,
            ),
          ),
          const SizedBox(height: 24),

          Text(
            'Payment Received!',
            style: AppTypography.displayLarge(
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your payment of \$${fare.toStringAsFixed(2)} was successfully processed.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 28),

          // Receipt Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(isDark ? 40 : 10),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _ReceiptItem(
                  label: 'Payment Method',
                  value: 'Flow Instant QR Pay',
                  icon: Icons.qr_code_2_rounded,
                  isDark: isDark,
                ),
                const Divider(height: 20),
                _ReceiptItem(
                  label: 'Transaction ID',
                  value: '#FLW-89312-EV',
                  icon: Icons.receipt_long_rounded,
                  isDark: isDark,
                ),
                const Divider(height: 20),
                _ReceiptItem(
                  label: 'Carbon Offset',
                  value: '0.94 kg CO₂ Saved 🌿',
                  icon: Icons.eco_rounded,
                  valueColor: const Color(0xFF10B981),
                  isDark: isDark,
                ),
                const Divider(height: 20),
                _ReceiptItem(
                  label: 'Total Paid',
                  value: '\$${fare.toStringAsFixed(2)}',
                  icon: Icons.check_circle_outline_rounded,
                  valueColor: const Color(0xFF00A5CF),
                  isBold: true,
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Actions
          PrimaryButton(
            text: 'Rate Driver & View Receipt',
            trailingIcon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
            onPressed: () => context.go('/receipt'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () {
                rideController.completeRide();
                rideController.resetRide();
                context.go('/home');
              },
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
                'Back to Home',
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ReceiptItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
  final bool isBold;
  final bool isDark;

  const _ReceiptItem({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
    this.isBold = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF00A5CF)),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            color: valueColor ?? (isDark ? Colors.white : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

// Vector QR Code Pattern
class _FlowQrCodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    final step = size.width / 16;

    // Corner Finder Patterns (Top-Left, Top-Right, Bottom-Left)
    _drawFinderPattern(canvas, const Offset(0, 0), step * 5, paint);
    _drawFinderPattern(canvas, Offset(size.width - step * 5, 0), step * 5, paint);
    _drawFinderPattern(canvas, Offset(0, size.height - step * 5), step * 5, paint);

    // Random QR data matrix modules
    const pattern = [
      [0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0],
      [1, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 1],
      [0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 0],
      [1, 1, 0, 1, 0, 1, 0, 0, 1, 1, 0, 1, 0, 1, 0, 1],
      [0, 0, 1, 0, 1, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0, 0],
      [1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1, 1],
      [0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0],
      [1, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 1],
      [0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0],
      [1, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1, 1],
      [0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 0],
      [1, 1, 0, 1, 0, 1, 0, 0, 1, 1, 0, 1, 0, 1, 0, 1],
      [0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0],
    ];

    for (int r = 0; r < pattern.length; r++) {
      for (int c = 0; c < pattern[r].length; c++) {
        // Skip corner regions
        if ((r < 5 && c < 5) || (r < 5 && c > 10) || (r > 7 && c < 5)) continue;
        if (pattern[r][c] == 1) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * step + 2, r * step + 2, step - 3, step - 3),
              const Radius.circular(2),
            ),
            paint,
          );
        }
      }
    }
  }

  void _drawFinderPattern(Canvas canvas, Offset offset, double size, Paint paint) {
    // Outer square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(offset.dx, offset.dy, size, size),
        const Radius.circular(8),
      ),
      paint,
    );
    // Inner white cutout
    final whitePaint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(offset.dx + size * 0.2, offset.dy + size * 0.2, size * 0.6, size * 0.6),
        const Radius.circular(5),
      ),
      whitePaint,
    );
    // Center dot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(offset.dx + size * 0.35, offset.dy + size * 0.35, size * 0.3, size * 0.3),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
