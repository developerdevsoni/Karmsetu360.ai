import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

class JumpingNotificationBell extends StatefulWidget {
  const JumpingNotificationBell({super.key});

  @override
  State<JumpingNotificationBell> createState() => _JumpingNotificationBellState();
}

class _JumpingNotificationBellState extends State<JumpingNotificationBell>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _unreadCount = 3; // Mock unread count

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Shake rotation: maps to turns of RotationTransition
    _animation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.04), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.04, end: -0.04), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.04, end: 0.03), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.03, end: -0.03), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.03, end: 0.0), weight: 20),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    // Shake every 4 seconds to attract user focus
    _startRepeatingAnimation();
  }

  void _startRepeatingAnimation() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 4));
      if (mounted && _unreadCount > 0) {
        await _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _unreadCount = 0); // Clear count visual
        context.push('/notifications');
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          RotationTransition(
            turns: _animation,
            child: Icon(
              Icons.notifications_outlined,
              color: AppColors.textOnSurfaceVariant,
              size: 24.sp,
            ),
          ),
          if (_unreadCount > 0)
            Positioned(
              right: -2.w,
              top: -2.h,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                constraints: BoxConstraints(
                  minWidth: 16.w,
                  minHeight: 16.w,
                ),
                child: Center(
                  child: Text(
                    '$_unreadCount',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.bold,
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
