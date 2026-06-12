import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/splash_page.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/employee/presentation/pages/employee_directory_page.dart';
import '../features/attendance/presentation/pages/attendance_dashboard_page.dart';
import '../features/payroll/presentation/pages/payroll_management_page.dart';
import '../features/more/presentation/pages/more_page.dart';
import '../features/more/presentation/pages/holiday_page.dart';
import '../features/more/presentation/pages/announcement_page.dart';
import '../features/more/presentation/pages/branch_page.dart';
import '../features/reports/presentation/pages/reports_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/task/presentation/pages/task_management_page.dart';
import '../features/leave/presentation/pages/leave_management_page.dart';
import '../features/leave/presentation/pages/leave_action_page.dart';
import '../features/leave/presentation/pages/on_leave_today_page.dart';
import '../features/notification/presentation/pages/notification_page.dart';
import '../features/shift/presentation/pages/shift_management_page.dart';
import '../core/utils/mock_data.dart' show LeaveRequest;
import '../shared/widgets/app_navigation_layouts.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _dashboardNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'dashboard_tab');
final GlobalKey<NavigatorState> _employeesNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'employees_tab');
final GlobalKey<NavigatorState> _attendanceNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'attendance_tab');
final GlobalKey<NavigatorState> _tasksNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'tasks_tab');
final GlobalKey<NavigatorState> _moreNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'more_tab');

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) async {
      const storage = FlutterSecureStorage();
      final token = await storage.read(key: 'auth_token');
      final isLoggingIn = state.matchedLocation == '/login';
      final isSplash = state.matchedLocation == '/';

      if (token == null) {
        if (isLoggingIn || isSplash) return null;
        return '/login';
      }

      if (isLoggingIn || isSplash) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),

      // Auth
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),

      // Nested Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ResponsiveNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _dashboardNavigatorKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _employeesNavigatorKey,
            routes: [
              GoRoute(
                path: '/employees',
                builder: (context, state) => const EmployeeDirectoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _attendanceNavigatorKey,
            routes: [
              GoRoute(
                path: '/attendance',
                builder: (context, state) => const AttendanceDashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _tasksNavigatorKey,
            routes: [
              GoRoute(
                path: '/tasks',
                builder: (context, state) => const TaskManagementPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _moreNavigatorKey,
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MorePage(),
              ),
            ],
          ),
        ],
      ),

      // Standalone sub-routes (accessible from More tab)
      GoRoute(
        path: '/holiday',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HolidayPage(),
      ),
      GoRoute(
        path: '/announcements',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AnnouncementPage(),
      ),
      GoRoute(
        path: '/branches',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BranchPage(),
      ),
      GoRoute(
        path: '/reports',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReportsPage(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/payroll',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PayrollManagementPage(),
      ),
      GoRoute(
        path: '/leaves',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LeaveManagementPage(),
      ),
      GoRoute(
        path: '/leave-action',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final req = state.extra as LeaveRequest;
          return LeaveActionPage(leaveRequest: req);
        },
      ),
      GoRoute(
        path: '/on-leave-today',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnLeaveTodayPage(),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationPage(),
      ),
      GoRoute(
        path: '/shifts',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ShiftManagementPage(),
      ),

    ],
  );
}
