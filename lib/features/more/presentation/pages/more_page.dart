import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Administration Hub',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              'Manage organizational settings and high-level configurations.',
              style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
            ),
            SizedBox(height: AppSpacing.lg),

            // Bento Grid Menu
            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildMenuCard(
                    context,
                    title: 'Holiday Management',
                    desc: 'Configure academic calendars, regional holidays, and custom school breaks for the upcoming session.',
                    icon: Icons.beach_access,
                    color: AppColors.secondaryContainer,
                    iconColor: AppColors.onSecondaryContainer,
                    routePath: '/holiday',
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _buildMenuCard(
                    context,
                    title: 'Announcement Center',
                    desc: 'Broadcast urgent notices to all staff members via push and email.',
                    icon: Icons.campaign_outlined,
                    color: AppColors.surfaceContainerHigh,
                    iconColor: AppColors.primary,
                    routePath: '/announcements',
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _buildMenuCard(
                    context,
                    title: 'Branch Management',
                    desc: 'Oversee multiple school locations and department hierarchies.',
                    icon: Icons.account_balance_outlined,
                    color: AppColors.surfaceContainerHigh,
                    iconColor: AppColors.primary,
                    routePath: '/branches',
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _buildMenuCard(
                    context,
                    title: 'Reports & Analytics',
                    desc: 'Generate comprehensive workforce, payroll, and attendance audits.',
                    icon: Icons.analytics_outlined,
                    color: AppColors.primary,
                    iconColor: Colors.white,
                    textColor: Colors.white,
                    descColor: Colors.white70,
                    routePath: '/reports',
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _buildMenuCard(
                    context,
                    title: 'Payroll Management',
                    desc: 'Manage payroll records, review salary distributions, and approve payslips.',
                    icon: Icons.payments_outlined,
                    color: AppColors.secondaryContainer,
                    iconColor: AppColors.onSecondaryContainer,
                    routePath: '/payroll',
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _buildMenuCard(
                    context,
                    title: 'System Settings',
                    desc: 'Global preferences, security protocols, and integration keys.',
                    icon: Icons.settings_outlined,
                    color: AppColors.surfaceContainerHigh,
                    iconColor: AppColors.primary,
                    routePath: '/settings',
                  ),
                ],
              ),
              desktop: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 8,
                        child: _buildMenuCard(
                          context,
                          title: 'Holiday Management',
                          desc: 'Configure academic calendars, regional holidays, and custom school breaks for the upcoming session.',
                          icon: Icons.beach_access,
                          color: AppColors.secondaryContainer,
                          iconColor: AppColors.onSecondaryContainer,
                          routePath: '/holiday',
                        ),
                      ),
                      SizedBox(width: AppSpacing.gutter),
                      Expanded(
                        flex: 4,
                        child: _buildMenuCard(
                          context,
                          title: 'Announcement Center',
                          desc: 'Broadcast urgent notices to all staff members via push and email.',
                          icon: Icons.campaign_outlined,
                          color: AppColors.surfaceContainerHigh,
                          iconColor: AppColors.primary,
                          routePath: '/announcements',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.gutter),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: _buildMenuCard(
                          context,
                          title: 'Branch Management',
                          desc: 'Oversee multiple school locations and department hierarchies.',
                          icon: Icons.account_balance_outlined,
                          color: AppColors.surfaceContainerHigh,
                          iconColor: AppColors.primary,
                          routePath: '/branches',
                        ),
                      ),
                      SizedBox(width: AppSpacing.gutter),
                      Expanded(
                        flex: 4,
                        child: _buildMenuCard(
                          context,
                          title: 'Reports & Analytics',
                          desc: 'Generate comprehensive workforce, payroll, and attendance audits.',
                          icon: Icons.analytics_outlined,
                          color: AppColors.primary,
                          iconColor: Colors.white,
                          textColor: Colors.white,
                          descColor: Colors.white70,
                          routePath: '/reports',
                        ),
                      ),
                      SizedBox(width: AppSpacing.gutter),
                      Expanded(
                        flex: 4,
                        child: _buildMenuCard(
                          context,
                          title: 'System Settings',
                          desc: 'Global preferences, security protocols, and integration keys.',
                          icon: Icons.settings_outlined,
                          color: AppColors.surfaceContainerHigh,
                          iconColor: AppColors.primary,
                          routePath: '/settings',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.gutter),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 12,
                        child: _buildMenuCard(
                          context,
                          title: 'Payroll Management',
                          desc: 'Manage payroll records, review salary distributions, and approve payslips.',
                          icon: Icons.payments_outlined,
                          color: AppColors.secondaryContainer,
                          iconColor: AppColors.onSecondaryContainer,
                          routePath: '/payroll',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xl),

            // Support Card
            AppCard(
              color: AppColors.surfaceContainerLow,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24.r,
                    backgroundImage: const NetworkImage('https://lh3.googleusercontent.com/aida-public/AB6AXuB5V-LOsKY92Pndc_MSA36Xc4ABBVm2DG_jimjnEZcAx6Nm15EauVndfhSyNuSSUAvJJp_QOWF9TSndQzYNm7TM8J_xz_h9BsQDTuioKrHneyQaakEX8d1ruvQKjAS_7cP1qFTDQj111eH0qAOLYiTpkQLwLRDwTtWoiJplHnLJVVhnoyubGTg4WQO8H44_QoUB7Vijjp6PbLbLSZL8svdb26L3R9SQlGzvae--lXdMdaxwU024kmVtYYkBwlI0WiynwJuiLGsQZNQ'),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need assistance?',
                          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        Text(
                          'Your dedicated account manager is available 9am-5pm.',
                          style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (!isMobile)
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Connecting to Live Support...')),
                        );
                      },
                      child: const Text('Contact Support'),
                    ),
                ],
              ),
            ),
            if (isMobile) ...[
              SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Contact Support',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Connecting to Live Support...')),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }


  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
    required Color iconColor,
    required String routePath,
    Color? textColor,
    Color? descColor,
  }) {
    return InkWell(
      onTap: () => context.push(routePath),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.level2,
          border: Border.all(color: AppColors.surfaceContainerHigh.withOpacity(0.5)),
        ),
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppRadius.base),
                  ),
                  child: Icon(icon, color: iconColor, size: 28.sp),
                ),
                Icon(Icons.arrow_forward, color: AppColors.outlineVariant, size: 20.sp),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor ?? AppColors.primary,
                  ),
            ),
            SizedBox(height: 4.h),
            Text(
              desc,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                color: descColor ?? AppColors.textOnSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple Helper for Custom Bento Grid layout
class GridArea {
  final int columnSpan;
  final int rowSpan;
  const GridArea.span(this.columnSpan, this.rowSpan);
}

class GridViewBento extends StatelessWidget {
  final List<Widget> children;
  final int crossAxisCount;
  final double spacing;
  final double childAspectRatio;

  const GridViewBento({
    super.key,
    required this.children,
    required this.crossAxisCount,
    required this.spacing,
    required this.childAspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    // We fall back to a simple Wrap or GridView if GridArea isn't natively supported,
    // but a Table layout is the most robust way to build custom Bento layouts in Flutter.
    return GridView.count(
      crossAxisCount: 3, // Group columns into 3 equal parts for bento layout
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      childAspectRatio: childAspectRatio,
      children: children,
    );
  }
}
