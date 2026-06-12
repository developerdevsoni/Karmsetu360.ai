import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/custom_widgets.dart';

class SystemNotification {
  final String id;
  final String title;
  final String body;
  final String type; // LEAVE, ATTENDANCE, PAYROLL, HOLIDAY, ANNOUNCEMENT, SYSTEM
  final DateTime timestamp;
  bool isRead;

  SystemNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final List<SystemNotification> _notifications = [
    SystemNotification(
      id: '1',
      title: 'Pending Leave Request',
      body: 'John Doe has applied for a 3-day Casual Leave starting from June 18.',
      type: 'LEAVE',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    SystemNotification(
      id: '2',
      title: 'Attendance Deviation',
      body: 'Sarah Connor missed checkout log for today\'s shift.',
      type: 'ATTENDANCE',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    SystemNotification(
      id: '3',
      title: 'Payroll Finalization Notice',
      body: 'Payroll draft sheet for June 2026 is ready. Please review and lock the payouts.',
      type: 'PAYROLL',
      timestamp: DateTime.now().subtract(const Duration(hours: 18)),
    ),
    SystemNotification(
      id: '4',
      title: 'New Announcement Broadcasted',
      body: 'Official notice regarding Summer Office Timings has been sent to all branches.',
      type: 'ANNOUNCEMENT',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    SystemNotification(
      id: '5',
      title: 'Upcoming Public Holiday',
      body: 'National Holiday (Independence Day) is scheduled on August 15. System records updated.',
      type: 'HOLIDAY',
      timestamp: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
    ),
  ];

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read.')),
    );
  }

  void _toggleRead(String id) {
    setState(() {
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _notifications[idx].isRead = true;
      }
    });
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'LEAVE':
        return Icons.pending_actions_outlined;
      case 'ATTENDANCE':
        return Icons.event_busy_outlined;
      case 'PAYROLL':
        return Icons.receipt_long_outlined;
      case 'ANNOUNCEMENT':
        return Icons.campaign_outlined;
      case 'HOLIDAY':
        return Icons.beach_access_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'LEAVE':
        return Colors.orange.shade800;
      case 'ATTENDANCE':
        return Colors.blue.shade800;
      case 'PAYROLL':
        return Colors.green.shade800;
      case 'ANNOUNCEMENT':
        return Colors.purple.shade800;
      case 'HOLIDAY':
        return Colors.red.shade800;
      default:
        return AppColors.primary;
    }
  }

  Color _getIconBgColor(String type) {
    switch (type) {
      case 'LEAVE':
        return Colors.orange.shade50;
      case 'ATTENDANCE':
        return Colors.blue.shade50;
      case 'PAYROLL':
        return Colors.green.shade50;
      case 'ANNOUNCEMENT':
        return Colors.purple.shade50;
      case 'HOLIDAY':
        return Colors.red.shade50;
      default:
        return AppColors.surfaceContainerLow;
    }
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
        ),
        actions: [
          if (_notifications.any((n) => !n.isRead))
            TextButton.icon(
              onPressed: _markAllAsRead,
              icon: const Icon(Icons.mark_chat_read_outlined, size: 18),
              label: const Text('Mark all read'),
              style: TextButton.styleFrom(foregroundColor: AppColors.secondary),
            ),
        ],
      ),
      body: SafeArea(
        child: _notifications.isEmpty
            ? const EmptyStateWidget(
                title: 'No Notifications',
                message: 'All caught up! We\'ll alert you when there is an update.',
                icon: Icons.notifications_none_outlined,
              )
            : ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile, vertical: AppSpacing.md),
                itemCount: _notifications.length,
                separatorBuilder: (_, __) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final n = _notifications[index];
                  return InkWell(
                    onTap: () {
                      _toggleRead(n.id);
                      if (n.type == 'LEAVE') {
                        context.push('/leaves');
                      } else if (n.type == 'ATTENDANCE') {
                        context.go('/attendance');
                      } else if (n.type == 'PAYROLL') {
                        context.push('/payroll');
                      } else if (n.type == 'ANNOUNCEMENT') {
                        context.push('/announcements');
                      } else if (n.type == 'HOLIDAY') {
                        context.push('/holiday');
                      }
                    },
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: AppCard(
                      padding: EdgeInsets.all(12.w),
                      color: n.isRead ? Colors.transparent : AppColors.surfaceContainerLow,
                      border: Border.all(
                        color: n.isRead
                            ? AppColors.surfaceContainerHigh.withOpacity(0.5)
                            : AppColors.secondary.withOpacity(0.2),
                        width: 1,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: _getIconBgColor(n.type),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_getIcon(n.type), color: _getIconColor(n.type), size: 20.sp),
                          ),
                          SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.title,
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: n.isRead ? FontWeight.w600 : FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _formatTimeAgo(n.timestamp),
                                      style: TextStyle(fontSize: 10.sp, color: AppColors.textOnSurfaceVariant),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  n.body,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.textOnSurfaceVariant,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!n.isRead) ...[
                            SizedBox(width: 8.w),
                            Center(
                              child: Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: const BoxDecoration(
                                  color: AppColors.secondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
