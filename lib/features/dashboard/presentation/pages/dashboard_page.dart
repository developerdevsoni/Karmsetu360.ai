import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../services/injection.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../employee/data/repositories/employee_repository.dart';
import '../../../attendance/data/repositories/attendance_repository.dart';
import '../../../leave/data/repositories/leave_repository.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    _syncDashboardData();
  }

  Future<void> _syncDashboardData() async {
    try {
      await Future.wait([
        getIt<EmployeeRepository>().getEmployees(),
        getIt<AttendanceRepository>().getLogs(),
        getIt<LeaveRepository>().getLeaves(),
      ]);
      if (mounted) {
        setState(() {});
      }
    } catch (_) {}
  }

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
                          onTap: () => context.go('/employees'),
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
                          onTap: () => context.go('/attendance'),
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
                          onTap: () => context.go('/attendance'),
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
                          onTap: () => context.push('/payroll'),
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
                    onTap: () => context.go('/employees'),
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
                    onTap: () => context.go('/attendance'),
                  ),
                  _buildMetricCard(
                    context,
                    title: 'ABSENT TODAY',
                    value: '$absentCount',
                    trend: 'High',
                    icon: Icons.error,
                    iconColor: AppColors.error,
                    iconBgColor: AppColors.errorContainer,
                    onTap: () => context.go('/attendance'),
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
                    onTap: () => context.push('/payroll'),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Main Content Section: Quick Actions & Quick Stats
            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildQuickActions(context),
                  SizedBox(height: AppSpacing.lg),
                  _buildQuickStats(context, pendingLeaves, onLeaveTodayCount),
                ],
              ),
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: _buildQuickActions(context),
                  ),
                  SizedBox(width: AppSpacing.gutter),
                  Expanded(
                    flex: 6,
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
    VoidCallback? onTap,
  }) {
    final card = AppCard(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: card,
      );
    }
    return card;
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
          childAspectRatio: 2.5,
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
              onTap: () => context.push('/leaves'),
            ),
            _buildActionBtn(
              context,
              label: 'Announcement Center',
              icon: Icons.campaign_outlined,
              onTap: () => context.push('/announcements'),
            ),
            _buildActionBtn(
              context,
              label: 'Generate Payroll',
              icon: Icons.receipt_long_outlined,
              backgroundColor: AppColors.primary,
              iconColor: Colors.white70,
              textColor: Colors.white,
              onTap: () => context.push('/payroll'),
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
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.level2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor ?? AppColors.primary, size: 20.sp),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: textColor ?? AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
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
          onTap: () => context.push('/branches'),
        ),
        SizedBox(height: AppSpacing.sm),
        _buildStatTile(
          context,
          icon: Icons.pending_actions,
          title: 'LEAVE REQUESTS',
          value: '$pendingLeaves Pending',
          color: AppColors.secondaryContainer,
          iconColor: AppColors.onSecondaryContainer,
          onTap: () => context.push('/leaves'),
        ),
        SizedBox(height: AppSpacing.sm),
        _buildStatTile(
          context,
          icon: Icons.weekend,
          title: 'ON LEAVE TODAY',
          value: '$onLeaveCount Staff',
          color: AppColors.surfaceContainer,
          onTap: () => context.push('/on-leave-today'),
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
    VoidCallback? onTap,
  }) {
    final card = AppCard(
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

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: card,
      );
    }
    return card;
  }
}
