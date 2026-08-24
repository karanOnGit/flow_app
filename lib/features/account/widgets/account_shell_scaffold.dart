import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

class AccountShellScaffold extends StatelessWidget {
  final Widget child;

  const AccountShellScaffold({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/trips')) return 1;
    if (location.startsWith('/payments')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0; // /home
  }

  void _onItemTapped(int index, BuildContext context) {
    HapticFeedback.mediumImpact();
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/trips');
        break;
      case 2:
        context.go('/payments');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A).withAlpha(240) : Colors.white.withAlpha(245),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isDark ? 90 : 25),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
              if (isDark)
                BoxShadow(
                  color: AppColors.primary.withAlpha(25),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavBarItem3D(
                icon: Icons.map_outlined,
                activeIcon: Icons.map_rounded,
                label: 'Home',
                isSelected: selectedIndex == 0,
                onTap: () => _onItemTapped(0, context),
              ),
              _NavBarItem3D(
                icon: Icons.history_rounded,
                activeIcon: Icons.history_rounded,
                label: 'Activity',
                isSelected: selectedIndex == 1,
                onTap: () => _onItemTapped(1, context),
              ),
              _NavBarItem3D(
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet_rounded,
                label: 'Wallet',
                isSelected: selectedIndex == 2,
                onTap: () => _onItemTapped(2, context),
              ),
              _NavBarItem3D(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Account',
                isSelected: selectedIndex == 3,
                onTap: () => _onItemTapped(3, context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem3D extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem3D({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavBarItem3D> createState() => _NavBarItem3DState();
}

class _NavBarItem3DState extends State<_NavBarItem3D> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.86).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutBack),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    HapticFeedback.selectionClick();
    _animController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    _animController.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          // No background highlight on active tabs
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  widget.isSelected ? widget.activeIcon : widget.icon,
                  size: widget.isSelected ? 24 : 22,
                  color: widget.isSelected
                      ? const Color(0xFF00A5CF)
                      : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: widget.isSelected
                      ? const Color(0xFF00A5CF)
                      : (isDark ? AppColors.textTertiaryDark : AppColors.textSecondary),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 2),
              // Subtle micro active dot indicator
              Container(
                width: widget.isSelected ? 4 : 0,
                height: widget.isSelected ? 4 : 0,
                decoration: BoxDecoration(
                  color: widget.isSelected ? const Color(0xFF00A5CF) : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
