import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class LeaveManagementPage extends StatefulWidget {
  const LeaveManagementPage({super.key});

  @override
  State<LeaveManagementPage> createState() => _LeaveManagementPageState();
}

class _LeaveManagementPageState extends State<LeaveManagementPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<LeaveRequest> _leaves = List.from(MockDatabase.leaveRequests);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _handleDecision(String id, String newStatus) {
    setState(() {
      final idx = _leaves.indexWhere((l) => l.id == id);
      if (idx != -1) {
        final updated = _leaves[idx].copyWith(status: newStatus);
        _leaves[idx] = updated;
        // Synchronize with database
        final dbIdx = MockDatabase.leaveRequests.indexWhere((l) => l.id == id);
        if (dbIdx != -1) {
          MockDatabase.leaveRequests[dbIdx] = updated;
        }

        // Also update attendance log state if approved
        if (newStatus == 'Approved') {
          final req = updated;
          final emp = MockDatabase.employees.firstWhere((e) => e.id == req.employeeId, orElse: () => MockDatabase.employees.first);
          final attendanceEntry = AttendanceRecord(
            id: 'att_leave_${req.id}',
            employeeId: req.employeeId,
            employeeName: req.employeeName,
            department: emp.department,
            date: req.startDate,
            status: 'On Leave',
          );
          MockDatabase.attendanceRecords.add(attendanceEntry);
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Leave request marked as $newStatus.'),
        backgroundColor: newStatus == 'Approved' ? AppColors.secondary : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    // Calculate pending count dynamically
    final pendingCount = _leaves.where((l) => l.status == 'Pending').length;

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(
          isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Title
            Text(
              'Leave Management',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'Review staff time-off applications and define leave policies.',
              style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
            ),
            SizedBox(height: AppSpacing.md),

            // Tabs Bar
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textOnSurfaceVariant,
              indicatorColor: AppColors.secondary,
              indicatorWeight: 3.h,
              tabs: const [
                Tab(text: 'Pending'),
                Tab(text: 'Approved'),
                Tab(text: 'Rejected'),
              ],
            ),
            SizedBox(height: AppSpacing.lg),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLeaveGrid(context, 'Pending', pendingCount),
                  _buildLeaveGrid(context, 'Approved', pendingCount),
                  _buildLeaveGrid(context, 'Rejected', pendingCount),
                ],
              ),
            ),
          ],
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
          const Spacer(),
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
          if (isPending) ...[
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _handleDecision(req.id, 'Rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.outline),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.base)),
                    ),
                    child: Text('Reject', style: TextStyle(fontSize: 12.sp)),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleDecision(req.id, 'Approved'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryContainer,
                      foregroundColor: AppColors.onSecondaryContainer,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.base)),
                    ),
                    child: Text('Approve', style: TextStyle(fontSize: 12.sp)),
                  ),
                ),
              ],
            ),
          ] else ...[
            const Spacer(),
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
