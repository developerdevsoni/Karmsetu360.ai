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

class LeaveActionPage extends StatefulWidget {
  final LeaveRequest leaveRequest;

  const LeaveActionPage({super.key, required this.leaveRequest});

  @override
  State<LeaveActionPage> createState() => _LeaveActionPageState();
}

class _LeaveActionPageState extends State<LeaveActionPage> {
  final _commentsController = TextEditingController();
  bool _isLoading = false;

  void _processLeave(String action) async {
    setState(() => _isLoading = true);
    final comment = _commentsController.text.trim().isNotEmpty
        ? _commentsController.text.trim()
        : (action == 'APPROVED' ? 'Approved by Admin' : 'Rejected by Admin');
    
    try {
      await getIt<LeaveRepository>().processLeave(widget.leaveRequest.id, action, comment);
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Leave request has been successfully ${action.toLowerCase()}!'),
            backgroundColor: action == 'APPROVED' ? AppColors.secondary : AppColors.error,
          ),
        );
        context.pop(true); // Pop back and return true to indicate change
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing request: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  Color _getLeaveTypeColor(String type) {
    switch (type) {
      case 'Sick Leave':
        return Colors.red.shade800;
      case 'Casual Leave':
        return Colors.orange.shade800;
      case 'Unpaid':
        return Colors.blue.shade800;
      default:
        return AppColors.primary;
    }
  }

  Color _getLeaveTypeBg(String type) {
    switch (type) {
      case 'Sick Leave':
        return Colors.red.shade50;
      case 'Casual Leave':
        return Colors.orange.shade50;
      case 'Unpaid':
        return Colors.blue.shade50;
      default:
        return AppColors.surfaceContainerLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.leaveRequest;
    final startStr = '${req.startDate.day}/${req.startDate.month}/${req.startDate.year}';
    final endStr = '${req.endDate.day}/${req.endDate.month}/${req.endDate.year}';
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Process Leave Request'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/leaves'),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop),
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(maxWidth: 600.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Employee Info Card
                        AppCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28.r,
                                backgroundImage: req.avatarUrl.isNotEmpty
                                    ? NetworkImage(req.avatarUrl)
                                    : null,
                                backgroundColor: AppColors.surfaceContainerHigh,
                                child: req.avatarUrl.isEmpty
                                    ? Icon(Icons.person, size: 28.sp, color: AppColors.outline)
                                    : null,
                              ),
                              SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      req.employeeName,
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      req.designation.toUpperCase(),
                                      style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColors.outline, letterSpacing: 0.5),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        // Details Card
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Request Details',
                                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                              const Divider(height: 24),
                              
                              // Row: Leave Type
                              _buildDetailRow(
                                label: 'Leave Type',
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: _getLeaveTypeBg(req.leaveType),
                                    borderRadius: BorderRadius.circular(AppRadius.full),
                                  ),
                                  child: Text(
                                    req.leaveType,
                                    style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: _getLeaveTypeColor(req.leaveType)),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Row: Duration
                              _buildDetailRow(
                                label: 'Duration',
                                child: Text(
                                  '$startStr - $endStr',
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Row: Total Days
                              _buildDetailRow(
                                label: 'Total Days',
                                child: Text(
                                  '${req.days} Days',
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Row: Remaining Leave Balance
                              _buildDetailRow(
                                label: 'Remaining Balance',
                                child: Text(
                                  '${req.remainingDays} Days Left',
                                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.secondary),
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Row: Reason
                              CrossAxisAlignment.start == CrossAxisAlignment.start
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Reason for Time-off',
                                          style: TextStyle(fontSize: 11.sp, color: AppColors.textOnSurfaceVariant),
                                        ),
                                        SizedBox(height: 4.h),
                                        Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(12.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceContainerLow,
                                            borderRadius: BorderRadius.circular(AppRadius.md),
                                          ),
                                          child: Text(
                                            req.reason,
                                            style: TextStyle(fontSize: 13.sp, fontStyle: FontStyle.italic, color: AppColors.primary, height: 1.3),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Container(),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        // Action input Card
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Processing Comments',
                                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                              SizedBox(height: AppSpacing.base),
                              TextField(
                                controller: _commentsController,
                                maxLines: 3,
                                style: TextStyle(fontSize: 13.sp),
                                decoration: InputDecoration(
                                  hintText: 'Enter approval or rejection remarks...',
                                  hintStyle: TextStyle(fontSize: 13.sp, color: AppColors.outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                    borderSide: const BorderSide(color: AppColors.outlineVariant),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(AppRadius.md),
                                    borderSide: const BorderSide(color: AppColors.primary),
                                  ),
                                ),
                              ),
                              SizedBox(height: AppSpacing.lg),

                              // Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _processLeave('REJECTED'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.error,
                                        side: const BorderSide(color: AppColors.error),
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                                      ),
                                      child: Text('Reject Request', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                  SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _processLeave('APPROVED'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.secondaryContainer,
                                        foregroundColor: AppColors.onSecondaryContainer,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                                      ),
                                      child: Text('Approve Request', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildDetailRow({required String label, required Widget child}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
        ),
        child,
      ],
    );
  }
}
