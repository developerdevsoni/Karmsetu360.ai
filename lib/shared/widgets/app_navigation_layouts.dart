import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'responsive_layout.dart';

class NavigationItem {
  final String label;
  final IconData icon;
  final String routePath;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.routePath,
  });
}

class ResponsiveNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ResponsiveNavigationShell({
    super.key,
    required this.navigationShell,
  });

  static const List<NavigationItem> items = [
    NavigationItem(label: 'Dashboard', icon: Icons.dashboard_outlined, routePath: '/dashboard'),
    NavigationItem(label: 'Employees', icon: Icons.badge_outlined, routePath: '/employees'),
    NavigationItem(label: 'Attendance', icon: Icons.event_available_outlined, routePath: '/attendance'),
    NavigationItem(label: 'Payroll', icon: Icons.payments_outlined, routePath: '/payroll'),
    NavigationItem(label: 'More', icon: Icons.menu, routePath: '/more'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(64.h + MediaQuery.paddingOf(context).top),
        child: const SafeArea(bottom: false, child: AppHeader()),
      ),
      body: ResponsiveLayout(
        mobile: MobileLayout(
          navigationShell: navigationShell,
          items: items,
        ),
        tablet: DesktopTabletLayout(
          navigationShell: navigationShell,
          items: items,
          isTablet: true,
        ),
        desktop: DesktopTabletLayout(
          navigationShell: navigationShell,
          items: items,
          isTablet: false,
        ),
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64.h,
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveLayout.isMobile(context)
            ? AppSpacing.marginMobile
            : AppSpacing.marginDesktop,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.location_city, color: AppColors.primary, size: 24.sp),
              SizedBox(width: AppSpacing.base),
              Text(
                'EduStaff Admin',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.notifications_outlined, color: AppColors.textOnSurfaceVariant, size: 24.sp),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notifications (0 New)')),
                  );
                },
              ),
              SizedBox(width: AppSpacing.md),
              Container(
                width: 32.w,
                height: 32.w,
                decoration: const BoxDecoration(
                  color: AppColors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'JD',
                  style: TextStyle(
                    color: AppColors.onSecondaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MobileLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final List<NavigationItem> items;

  const MobileLayout({
    super.key,
    required this.navigationShell,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: navigationShell),
        SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppRadius.xl),
                topRight: Radius.circular(AppRadius.xl),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  offset: const Offset(0, -4),
                  blurRadius: 12,
                )
              ],
              border: const Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = navigationShell.currentIndex == index;

                if (isSelected) {
                  return InkWell(
                    onTap: () => navigationShell.goBranch(index),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, color: AppColors.secondary, size: 20.sp),
                          SizedBox(height: 2.h),
                          Text(
                            item.label,
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return InkWell(
                    onTap: () => navigationShell.goBranch(index),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.icon, color: AppColors.textOnSurfaceVariant, size: 20.sp),
                          Text(
                            item.label,
                            style: TextStyle(
                              color: AppColors.textOnSurfaceVariant,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class DesktopTabletLayout extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  final List<NavigationItem> items;
  final bool isTablet;

  const DesktopTabletLayout({
    super.key,
    required this.navigationShell,
    required this.items,
    required this.isTablet,
  });

  @override
  State<DesktopTabletLayout> createState() => _DesktopTabletLayoutState();
}

class _DesktopTabletLayoutState extends State<DesktopTabletLayout> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final double sidebarWidth = widget.isTablet
        ? 80.w
        : (_isHovered ? 240.w : 80.w);

    return Row(
      children: [
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: sidebarWidth,
            height: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              border: Border(
                right: BorderSide(color: AppColors.outlineVariant.withOpacity(0.5)),
              ),
            ),
            child: Column(
              children: [
                SizedBox(height: AppSpacing.md),
                Expanded(
                  child: ListView.separated(
                    itemCount: widget.items.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8.h),
                    itemBuilder: (context, index) {
                      final item = widget.items[index];
                      final isSelected = widget.navigationShell.currentIndex == index;
                      final showFullText = !widget.isTablet && _isHovered;

                      return InkWell(
                        onTap: () => widget.navigationShell.goBranch(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.secondaryContainer.withOpacity(0.2)
                                : Colors.transparent,
                            border: Border(
                              right: isSelected
                                  ? const BorderSide(color: AppColors.secondary, width: 4)
                                  : BorderSide.none,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.icon,
                                color: isSelected ? AppColors.secondary : AppColors.textOnSurfaceVariant,
                                size: 24.sp,
                              ),
                              if (showFullText) ...[
                                SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isSelected ? AppColors.secondary : AppColors.textOnSurfaceVariant,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Footer settings button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                  child: InkWell(
                    onTap: () {
                      context.go('/settings');
                    },
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(AppRadius.base),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.settings_outlined, color: AppColors.textOnSurfaceVariant, size: 24.sp),
                          if (!widget.isTablet && _isHovered) ...[
                            SizedBox(width: AppSpacing.base),
                            Expanded(
                              child: Text(
                                'Settings',
                                style: TextStyle(
                                  color: AppColors.textOnSurfaceVariant,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            color: AppColors.background,
            child: widget.navigationShell,
          ),
        ),
      ],
    );
  }
}
