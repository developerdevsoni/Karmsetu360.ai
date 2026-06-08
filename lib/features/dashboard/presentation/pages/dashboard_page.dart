import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Dynamically calculate metrics from in-memory database
    final totalEmployeesCount = MockDatabase.employees.length;
    final presentCount = MockDatabase.attendanceRecords.where((r) => r.status == 'Present' || r.status == 'Late').length;
    final absentCount = MockDatabase.attendanceRecords.where((r) => r.status == 'Absent').length;
    final pendingLeaves = MockDatabase.leaveRequests.where((r) => r.status == 'Pending').length;
    final onLeaveTodayCount = MockDatabase.attendanceRecords.where((r) => r.status == 'On Leave').length;
    
    // Calculate payroll due
    final totalPayrollDue = MockDatabase.employees.fold<double>(
      0, (sum, emp) => sum + emp.baseSalary
    );

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          ResponsiveLayout.isMobile(context)
              ? AppSpacing.marginMobile
              : AppSpacing.marginDesktop,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Executive Overview',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        "Welcome back, Director. Here is today's institutional pulse.",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 14.sp, color: AppColors.textOnSurfaceVariant),
                      SizedBox(width: AppSpacing.xs),
                      Text(
                        'October 24, 2026',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),

            // Bento Grid: Overview Metrics
            ResponsiveLayout(
              mobile: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: 'TOTAL EMPLOYEES',
                          value: '$totalEmployeesCount',
                          trend: '+4%',
                          icon: Icons.group,
                          iconColor: AppColors.primary,
                          iconBgColor: AppColors.surfaceContainerHighest,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: 'PRESENT TODAY',
                          value: '$presentCount',
                          trend: '${((presentCount/totalEmployeesCount)*100).toStringAsFixed(1)}%',
                          icon: Icons.check_circle,
                          iconColor: AppColors.onSecondaryContainer,
                          iconBgColor: AppColors.secondaryContainer,
                          borderLeftColor: AppColors.secondaryContainer,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: 'ABSENT TODAY',
                          value: '$absentCount',
                          trend: 'High',
                          icon: Icons.error_outline,
                          iconColor: AppColors.error,
                          iconBgColor: AppColors.errorContainer,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: 'PAYROLL DUE',
                          value: '\$${totalPayrollDue.toStringAsFixed(0)}',
                          trend: '',
                          icon: Icons.payments,
                          iconColor: Colors.white70,
                          iconBgColor: Colors.white10,
                          backgroundColor: AppColors.primaryContainer,
                          textColor: Colors.white,
                          iconBoxShadow: false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              desktop: GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.gutter,
                mainAxisSpacing: AppSpacing.gutter,
                childAspectRatio: 1.6,
                children: [
                  _buildMetricCard(
                    context,
                    title: 'TOTAL EMPLOYEES',
                    value: '$totalEmployeesCount',
                    trend: '+4%',
                    icon: Icons.group,
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.surfaceContainerHighest,
                  ),
                  _buildMetricCard(
                    context,
                    title: 'PRESENT TODAY',
                    value: '$presentCount',
                    trend: '${((presentCount/totalEmployeesCount)*100).toStringAsFixed(1)}%',
                    icon: Icons.check_circle,
                    iconColor: AppColors.onSecondaryContainer,
                    iconBgColor: AppColors.secondaryContainer,
                    borderLeftColor: AppColors.secondaryContainer,
                  ),
                  _buildMetricCard(
                    context,
                    title: 'ABSENT TODAY',
                    value: '$absentCount',
                    trend: 'High',
                    icon: Icons.error,
                    iconColor: AppColors.error,
                    iconBgColor: AppColors.errorContainer,
                  ),
                  _buildMetricCard(
                    context,
                    title: 'PAYROLL DUE',
                    value: '\$${totalPayrollDue.toStringAsFixed(0)}',
                    trend: '',
                    icon: Icons.payments,
                    iconColor: Colors.white70,
                    iconBgColor: Colors.white10,
                    backgroundColor: AppColors.primaryContainer,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Middle Section: Charts & Activities
            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildChartCard(context),
                  SizedBox(height: AppSpacing.lg),
                  _buildActivityCard(context),
                ],
              ),
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: _buildChartCard(context),
                  ),
                  SizedBox(width: AppSpacing.gutter),
                  Expanded(
                    flex: 5,
                    child: _buildActivityCard(context),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Bottom Section: Performers, Actions & Quick Stats
            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildQuickActions(context),
                  SizedBox(height: AppSpacing.lg),
                  _buildTopPerformers(context),
                  SizedBox(height: AppSpacing.lg),
                  _buildQuickStats(context, pendingLeaves, onLeaveTodayCount),
                ],
              ),
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _buildQuickActions(context),
                  ),
                  SizedBox(width: AppSpacing.gutter),
                  Expanded(
                    flex: 6,
                    child: _buildTopPerformers(context),
                  ),
                  SizedBox(width: AppSpacing.gutter),
                  Expanded(
                    flex: 3,
                    child: _buildQuickStats(context, pendingLeaves, onLeaveTodayCount),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String trend,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    Color? borderLeftColor,
    Color? backgroundColor,
    Color? textColor,
    bool iconBoxShadow = true,
  }) {
    return AppCard(
      color: backgroundColor,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
      border: borderLeftColor != null
          ? Border(
              left: BorderSide(color: borderLeftColor, width: 4.w),
              top: BorderSide(color: AppColors.surfaceContainerHigh.withOpacity(0.4)),
              right: BorderSide(color: AppColors.surfaceContainerHigh.withOpacity(0.4)),
              bottom: BorderSide(color: AppColors.surfaceContainerHigh.withOpacity(0.4)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: iconColor, size: 20.sp),
              ),
              if (trend.isNotEmpty)
                Text(
                  trend,
                  style: TextStyle(
                    color: trend.startsWith('+') ? AppColors.secondary : AppColors.textOnSurfaceVariant,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: textColor?.withOpacity(0.7) ?? AppColors.textOnSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor ?? AppColors.primary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance Analytics',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Weekly engagement and trend analysis',
                    style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  'Last 7 Days',
                  style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          // Custom Drawn Simple Weekly Chart
          SizedBox(
            height: 180.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar('Mon', 0.85, false),
                _buildBar('Tue', 0.92, false),
                _buildBar('Wed', 0.78, false),
                _buildBar('Thu', 0.88, false),
                _buildBar('Today', 0.94, true),
                _buildBar('Sat', 0.0, false),
                _buildBar('Sun', 0.0, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(String day, double percentage, bool isToday) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
            width: 32.w,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.base),
            ),
            child: FractionallySizedBox(
              heightFactor: percentage,
              child: Container(
                width: 28.w,
                decoration: BoxDecoration(
                  color: isToday ? AppColors.primary : AppColors.secondaryContainer,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.base)),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          day,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            color: isToday ? AppColors.primary : AppColors.textOnSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Activity',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Icon(Icons.history, color: AppColors.textOnSurfaceVariant, size: 20.sp),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: MockDatabase.recentActivities.length,
            separatorBuilder: (_, __) => SizedBox(height: 16.h),
            itemBuilder: (context, index) {
              final act = MockDatabase.recentActivities[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(act.icon, color: AppColors.secondary, size: 16.sp),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          act.title,
                          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        Text(
                          act.description,
                          style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                        ),
                        Text(
                          act.timeAgo,
                          style: TextStyle(fontSize: 10.sp, color: AppColors.outline),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.sm),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          childAspectRatio: 1.1,
          children: [
            _buildActionBtn(
              context,
              label: 'Add Employee',
              icon: Icons.person_add_outlined,
              onTap: () => context.go('/employees'),
            ),
            _buildActionBtn(
              context,
              label: 'Approve Leave',
              icon: Icons.task_alt,
              backgroundColor: AppColors.secondaryContainer,
              iconColor: AppColors.onSecondaryContainer,
              onTap: () => context.go('/attendance'), // We navigate to Leaves inside Attendance/Settings
            ),
            _buildActionBtn(
              context,
              label: 'Create Shift',
              icon: Icons.schedule,
              onTap: () => context.go('/shifts'),
            ),
            _buildActionBtn(
              context,
              label: 'Generate Payroll',
              icon: Icons.receipt_long_outlined,
              backgroundColor: AppColors.primary,
              iconColor: Colors.white70,
              textColor: Colors.white,
              onTap: () => context.go('/payroll'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionBtn(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    Color? backgroundColor,
    Color? iconColor,
    Color? textColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Ink(
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.level2,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor ?? AppColors.primary, size: 24.sp),
            SizedBox(height: 8.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: textColor ?? AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPerformers(BuildContext context) {
    // Top 3 employees rated highest
    final topPerformers = MockDatabase.employees.toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final displayPerformers = topPerformers.take(3).toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Top Performing Employees',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => context.go('/employees'),
                child: Text(
                  'VIEW ALL',
                  style: TextStyle(fontSize: 11.sp, color: AppColors.secondary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(1.5),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.outlineVariant, width: 0.5)),
                ),
                children: [
                  TableCell(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Text(
                        'Name',
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.textOnSurfaceVariant),
                      ),
                    ),
                  ),
                  TableCell(
                    child: Text(
                      'Department',
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.textOnSurfaceVariant),
                    ),
                  ),
                  TableCell(
                    child: Text(
                      'Score',
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: AppColors.textOnSurfaceVariant),
                    ),
                  ),
                ],
              ),
              ...displayPerformers.map(
                (emp) => TableRow(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0x1F747878), width: 0.5)),
                  ),
                  children: [
                    TableCell(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14.r,
                              backgroundImage: NetworkImage(emp.avatarUrl),
                            ),
                            SizedBox(width: AppSpacing.base),
                            Expanded(
                              child: Text(
                                emp.name,
                                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TableCell(
                      child: Text(
                        emp.department,
                        style: TextStyle(fontSize: 13.sp, color: AppColors.textOnSurfaceVariant),
                      ),
                    ),
                    TableCell(
                      child: Row(
                        children: [
                          Icon(Icons.star, color: AppColors.secondary, size: 14.sp),
                          SizedBox(width: 2.w),
                          Text(
                            '${emp.rating}',
                            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, int pendingLeaves, int onLeaveCount) {
    return Column(
      children: [
        _buildStatTile(
          context,
          icon: Icons.apartment,
          title: 'ACTIVE BRANCHES',
          value: '${MockDatabase.branches.length} Units',
          color: AppColors.surfaceContainerHighest,
        ),
        SizedBox(height: AppSpacing.sm),
        _buildStatTile(
          context,
          icon: Icons.pending_actions,
          title: 'LEAVE REQUESTS',
          value: '$pendingLeaves Pending',
          color: AppColors.secondaryContainer,
          iconColor: AppColors.onSecondaryContainer,
        ),
        SizedBox(height: AppSpacing.sm),
        _buildStatTile(
          context,
          icon: Icons.weekend,
          title: 'ON LEAVE TODAY',
          value: '$onLeaveCount Staff',
          color: AppColors.surfaceContainer,
        ),
      ],
    );
  }

  Widget _buildStatTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    Color? iconColor,
  }) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20.sp),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColors.textOnSurfaceVariant),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
