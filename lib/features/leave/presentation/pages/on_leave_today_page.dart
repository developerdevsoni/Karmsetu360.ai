import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../services/injection.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../data/repositories/leave_repository.dart';

class OnLeaveTodayPage extends StatefulWidget {
  const OnLeaveTodayPage({super.key});

  @override
  State<OnLeaveTodayPage> createState() => _OnLeaveTodayPageState();
}

class _OnLeaveTodayPageState extends State<OnLeaveTodayPage> {
  List<LeaveRequest> _leaves = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLeaves();
  }

  void _loadLeaves() async {
    try {
      final list = await getIt<LeaveRepository>().getLeaves();
      setState(() {
        _leaves = list;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final today = DateTime.now();

    // Filter approved leaves that cover today
    final activeLeavesToday = _leaves.where((l) {
      if (l.status != 'Approved') return false;
      // Strip time parts for comparison
      final start = DateTime(l.startDate.year, l.startDate.month, l.startDate.day);
      final end = DateTime(l.endDate.year, l.endDate.month, l.endDate.day);
      final todayDate = DateTime(today.year, today.month, today.day);
      return (todayDate.isAtSameMomentAs(start) || todayDate.isAfter(start)) &&
             (todayDate.isAtSameMomentAs(end) || todayDate.isBefore(end));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff On Leave Today'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : activeLeavesToday.isEmpty
                ? const EmptyStateWidget(
                    title: 'No Staff On Leave',
                    message: 'All staff members are scheduled for duties today.',
                    icon: Icons.check_circle_outline,
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop),
                    itemCount: activeLeavesToday.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final req = activeLeavesToday[index];
                      final startStr = '${req.startDate.day}/${req.startDate.month}/${req.startDate.year}';
                      final endStr = '${req.endDate.day}/${req.endDate.month}/${req.endDate.year}';

                      return AppCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24.r,
                              backgroundImage: req.avatarUrl.isNotEmpty
                                  ? NetworkImage(req.avatarUrl)
                                  : null,
                              backgroundColor: AppColors.surfaceContainerHigh,
                              child: req.avatarUrl.isEmpty
                                  ? Icon(Icons.person, size: 24.sp, color: AppColors.outline)
                                  : null,
                            ),
                            SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    req.employeeName,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Text(
                                    '${req.designation.toUpperCase()}  •  ${req.leaveType}',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: AppColors.textOnSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Duration: $startStr - $endStr (${req.days} days)',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
