import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../services/injection.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../data/repositories/leave_repository.dart';

class LeaveManagementPage extends StatefulWidget {
  const LeaveManagementPage({super.key});

  @override
  State<LeaveManagementPage> createState() => _LeaveManagementPageState();
}

class _LeaveManagementPageState extends State<LeaveManagementPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<LeaveRequest> _leaves = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadLeaves();
  }

  Future<void> _loadLeaves() async {
    setState(() => _isLoading = true);
    try {
      final list = await getIt<LeaveRepository>().getLeaves();
      setState(() {
        _leaves = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load leaves: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _handleDecision(String id, String newStatus) async {
    setState(() => _isLoading = true);
    try {
      final actionStr = newStatus == 'Approved' ? 'APPROVED' : 'REJECTED';
      await getIt<LeaveRepository>().processLeave(id, actionStr, 'Processed by Admin');
      
      final list = await getIt<LeaveRepository>().getLeaves();
      setState(() {
        _leaves = list;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Leave request marked as $newStatus.'),
            backgroundColor: newStatus == 'Approved' ? AppColors.secondary : AppColors.error,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update leave request: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    // Calculate pending count dynamically
    final pendingCount = _leaves.where((l) => l.status == 'Pending').length;

    final showAppBar = context.canPop();

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                onPressed: () => context.pop(),
              ),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile
                ? AppSpacing.marginMobile
                : AppSpacing.marginDesktop,
            vertical: isMobile
                ? AppSpacing.marginMobile
                : AppSpacing.marginDesktop,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Title
              Text(
                'Leave Management',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                'Review staff time-off applications and define leave policies.',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textOnSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.md),

              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor:
                AppColors.textOnSurfaceVariant,
                indicatorColor: AppColors.secondary,
                indicatorWeight: 3.h,
                tabs: const [
                  Tab(text: 'Pending'),
                  Tab(text: 'Approved'),
                  Tab(text: 'Rejected'),
                ],
              ),

              SizedBox(height: AppSpacing.lg),

              Expanded(
                child: _isLoading && _leaves.isEmpty
                    ? const LoadingWidget()
                    : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLeaveGrid(
                        context, 'Pending', pendingCount),
                    _buildLeaveGrid(
                        context, 'Approved', pendingCount),
                    _buildLeaveGrid(
                        context, 'Rejected', pendingCount),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveGrid(BuildContext context, String filterStatus, int pendingCount) {
    final filtered = _leaves.where((l) => l.status == filterStatus).toList();
    final isMobile = ResponsiveLayout.isMobile(context);

    if (filtered.isEmpty) {
      return EmptyStateWidget(
        title: 'No $filterStatus Requests',
        message: 'No leave requests found matching this status filter.',
        icon: Icons.assignment_turned_in_outlined,
      );
    }

    return ResponsiveLayout(
      mobile: ListView.separated(
        itemCount: filtered.length,
        separatorBuilder: (_, __) => SizedBox(height: 16.h),
        itemBuilder: (context, index) => _buildLeaveCard(context, filtered[index]),
      ),
      desktop: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 8,
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveLayout.isTablet(context) ? 1 : 2,
                crossAxisSpacing: AppSpacing.gutter,
                mainAxisSpacing: AppSpacing.gutter,
                childAspectRatio: 1.6,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) => _buildLeaveCard(context, filtered[index]),
            ),
          ),
          if (!isMobile && filterStatus == 'Pending') ...[
            SizedBox(width: AppSpacing.gutter),
            SizedBox(
              width: 260.w,
              child: _buildDecisionSummaryCard(pendingCount),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLeaveCard(BuildContext context, LeaveRequest req) {
    final startStr = '${req.startDate.day}/${req.startDate.month}/${req.startDate.year}';
    final endStr = '${req.endDate.day}/${req.endDate.month}/${req.endDate.year}';
    final isPending = req.status == 'Pending';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundImage: NetworkImage(req.avatarUrl),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      req.employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Text(
                      req.designation.toUpperCase(),
                      style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, color: AppColors.outline, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: _getLeaveTypeBg(req.leaveType),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  req.leaveType,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: _getLeaveTypeColor(req.leaveType),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_month_outlined, size: 16.sp, color: AppColors.textOnSurfaceVariant),
                    SizedBox(width: 4.w),
                    Text(
                      '$startStr - $endStr (${req.days} Days)',
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 16.sp, color: AppColors.outline),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        '"${req.reason}"',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.sp, fontStyle: FontStyle.italic, color: AppColors.textOnSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (isPending)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final processed = await context.push('/leave-action', extra: req);
                            if (processed == true) {
                              _loadLeaves();
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.outline),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.base)),
                          ),
                          child: Text('Review / Reject', style: TextStyle(fontSize: 12.sp)),
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final processed = await context.push('/leave-action', extra: req);
                            if (processed == true) {
                              _loadLeaves();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryContainer,
                            foregroundColor: AppColors.onSecondaryContainer,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.base)),
                          ),
                          child: Text('Review / Approve', style: TextStyle(fontSize: 12.sp)),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Decision recorded',
                        style: TextStyle(fontSize: 11.sp, color: AppColors.outline),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: req.status == 'Approved'
                              ? AppColors.secondaryContainer.withOpacity(0.15)
                              : AppColors.errorContainer.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          req.status,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            color: req.status == 'Approved' ? AppColors.onSecondaryContainer : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecisionSummaryCard(int pendingCount) {
    return AppCard(
      color: AppColors.surfaceContainerLow,
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty, size: 40.sp, color: AppColors.secondary),
          SizedBox(height: AppSpacing.sm),
          Text(
            '$pendingCount',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 40.sp,
                ),
          ),
          Text(
            'Pending Decisions'.toUpperCase(),
            style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColors.textOnSurfaceVariant, letterSpacing: 0.5),
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            'Expected response:\nWithin 24 hours',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

  Color _getLeaveTypeBg(String type) {
    switch (type) {
      case 'Sick Leave':
        return AppColors.secondaryContainer.withOpacity(0.2);
      case 'Casual Leave':
        return AppColors.surfaceContainerHighest;
      case 'Unpaid':
        return AppColors.errorContainer.withOpacity(0.2);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  Color _getLeaveTypeColor(String type) {
    switch (type) {
      case 'Sick Leave':
        return AppColors.onSecondaryContainer;
      case 'Casual Leave':
        return AppColors.primary;
      case 'Unpaid':
        return AppColors.onErrorContainer;
      default:
        return AppColors.outline;
    }
  }
}
