import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../../services/injection.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';

class AttendanceDashboardPage extends StatelessWidget {
  const AttendanceDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AttendanceBloc>()..add(LoadAttendanceLogs()),
      child: Scaffold(
        body: BlocListener<AttendanceBloc, AttendanceState>(
          listener: (context, state) {
            if (state is AttendanceLoaded) {
              if (state.successMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.successMessage!),
                    backgroundColor: AppColors.secondary,
                  ),
                );
              }
              if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage!),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            }
          },
          child: const AttendanceView(),
        ),
        floatingActionButton: ResponsiveLayout.isMobile(context)
            ? BlocBuilder<AttendanceBloc, AttendanceState>(
                builder: (context, state) {
                  return FloatingActionButton.extended(
                    onPressed: () => _showManualEntryDialog(context),
                    backgroundColor: AppColors.primary,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: Text('Manual Log', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                  );
                },
              )
            : null,
      ),
    );
  }

  void _showManualEntryDialog(BuildContext context) {
    final bloc = BlocProvider.of<AttendanceBloc>(context);
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: const AddManualLogDialog(),
      ),
    );
  }
}

class AttendanceView extends StatelessWidget {
  const AttendanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Padding(
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance Overview',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Audit daily attendance logs and handle timesheet adjustments.',
                    style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                  ),
                ],
              ),
              if (!isMobile)
                PrimaryButton(
                  text: 'Manual Entry',
                  icon: Icons.add,
                  onPressed: () => _showManualEntryDialog(context),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),

          // Overview counters
          _buildMetricsRibbon(context),
          SizedBox(height: AppSpacing.lg),

          // Search and Filters
          _buildFilterBar(context),
          SizedBox(height: AppSpacing.md),

          // Log List Table
          Expanded(
            child: BlocBuilder<AttendanceBloc, AttendanceState>(
              builder: (context, state) {
                if (state is AttendanceLoading) {
                  return const LoadingWidget();
                } else if (state is AttendanceLoaded) {
                  final list = state.filteredRecords;
                  if (list.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No Logs Found',
                      message: 'Try modifying your filter options.',
                    );
                  }

                  return AppCard(
                    padding: EdgeInsets.zero,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: isMobile ? 24.w : 56.w,
                          columns: const [
                            DataColumn(label: Text('Employee')),
                            DataColumn(label: Text('Department')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Clock In')),
                            DataColumn(label: Text('Clock Out')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: list.map((rec) => _buildRow(context, rec)).toList(),
                        ),
                      ),
                    ),
                  );
                } else if (state is AttendanceError) {
                  return ErrorStateWidget(
                    message: state.message,
                    onRetry: () => context.read<AttendanceBloc>().add(LoadAttendanceLogs()),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showManualEntryDialog(BuildContext context) {
    final bloc = BlocProvider.of<AttendanceBloc>(context);
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: const AddManualLogDialog(),
      ),
    );
  }

  Widget _buildMetricsRibbon(BuildContext context) {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        final present = state is AttendanceLoaded ? state.presentCount : 0;
        final lateCount = state is AttendanceLoaded ? state.lateCount : 0;
        final absent = state is AttendanceLoaded ? state.absentCount : 0;
        final leave = state is AttendanceLoaded ? state.leaveCount : 0;

        return ResponsiveLayout(
          mobile: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 2.2,
            children: [
              _buildMetricTile(context, label: 'Present Today', value: '$present', color: AppColors.primaryContainer, iconColor: Colors.white, icon: Icons.check_circle_outline),
              _buildMetricTile(context, label: 'Late Arrivals', value: '$lateCount', color: AppColors.secondaryContainer, iconColor: AppColors.onSecondaryContainer, icon: Icons.schedule),
              _buildMetricTile(context, label: 'Absent', value: '$absent', color: AppColors.errorContainer, iconColor: AppColors.onErrorContainer, icon: Icons.error_outline),
              _buildMetricTile(context, label: 'On Leave', value: '$leave', color: AppColors.surfaceContainerHigh, iconColor: AppColors.primary, icon: Icons.weekend_outlined),
            ],
          ),
          desktop: Row(
            children: [
              Expanded(child: _buildMetricTile(context, label: 'Present Today', value: '$present', color: AppColors.primaryContainer, iconColor: Colors.white, icon: Icons.check_circle_outline)),
              SizedBox(width: AppSpacing.md),
              Expanded(child: _buildMetricTile(context, label: 'Late Arrivals', value: '$lateCount', color: AppColors.secondaryContainer, iconColor: AppColors.onSecondaryContainer, icon: Icons.schedule)),
              SizedBox(width: AppSpacing.md),
              Expanded(child: _buildMetricTile(context, label: 'Absent', value: '$absent', color: AppColors.errorContainer, iconColor: AppColors.onErrorContainer, icon: Icons.error_outline)),
              SizedBox(width: AppSpacing.md),
              Expanded(child: _buildMetricTile(context, label: 'On Leave Today', value: '$leave', color: AppColors.surfaceContainerHigh, iconColor: AppColors.primary, icon: Icons.weekend_outlined)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricTile(BuildContext context, {required String label, required String value, required Color color, required Color iconColor, required IconData icon}) {
    return AppCard(
      color: color,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12.h),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24.sp),
          SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                  color: iconColor.withOpacity(0.8),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    final bloc = context.read<AttendanceBloc>();

    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        final currentStatus = state is AttendanceLoaded ? state.statusFilter : 'All';
        final currentDept = state is AttendanceLoaded ? state.deptFilter : 'All';

        // Extract list of all departments from Mock database for filters
        final depts = MockDatabase.employees.map((e) => e.department).toSet().toList();

        return ResponsiveLayout(
          mobile: Column(
            children: [
              TextField(
                onChanged: (val) => bloc.add(SearchAttendanceLogs(val)),
                style: TextStyle(fontSize: 14.sp),
                decoration: const InputDecoration(
                  hintText: 'Search by employee name...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.base),
                      ),
                      child: DropdownButton<String>(
                        value: currentStatus,
                        underline: const SizedBox(),
                        style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.bold),
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All Status')),
                          DropdownMenuItem(value: 'Present', child: Text('Present')),
                          DropdownMenuItem(value: 'Late', child: Text('Late')),
                          DropdownMenuItem(value: 'Absent', child: Text('Absent')),
                          DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                        ],
                        onChanged: (val) {
                          if (val != null) bloc.add(FilterAttendanceLogs(status: val, department: currentDept));
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.base),
                      ),
                      child: DropdownButton<String>(
                        value: currentDept,
                        underline: const SizedBox(),
                        style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.bold),
                        items: [
                          const DropdownMenuItem(value: 'All', child: Text('All Depts')),
                          ...depts.map((d) => DropdownMenuItem(value: d, child: Text(d))),
                        ],
                        onChanged: (val) {
                          if (val != null) bloc.add(FilterAttendanceLogs(status: currentStatus, department: val));
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          desktop: Row(
            children: [
              Expanded(
                flex: 4,
                child: TextField(
                  onChanged: (val) => bloc.add(SearchAttendanceLogs(val)),
                  style: TextStyle(fontSize: 14.sp),
                  decoration: const InputDecoration(
                    hintText: 'Search logs by employee name or department...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.base),
                ),
                child: DropdownButton<String>(
                  value: currentStatus,
                  underline: const SizedBox(),
                  style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.bold),
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Status')),
                    DropdownMenuItem(value: 'Present', child: Text('Present')),
                    DropdownMenuItem(value: 'Late', child: Text('Late')),
                    DropdownMenuItem(value: 'Absent', child: Text('Absent')),
                    DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                  ],
                  onChanged: (val) {
                    if (val != null) bloc.add(FilterAttendanceLogs(status: val, department: currentDept));
                  },
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadius.base),
                ),
                child: DropdownButton<String>(
                  value: currentDept,
                  underline: const SizedBox(),
                  style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.bold),
                  items: [
                    const DropdownMenuItem(value: 'All', child: Text('All Departments')),
                    ...depts.map((d) => DropdownMenuItem(value: d, child: Text(d))),
                  ],
                  onChanged: (val) {
                    if (val != null) bloc.add(FilterAttendanceLogs(status: currentStatus, department: val));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  DataRow _buildRow(BuildContext context, AttendanceRecord rec) {
    final formattedDate = '${rec.date.day}/${rec.date.month}/${rec.date.year}';
    final clockInStr = rec.clockIn != null ? '${rec.clockIn!.hour.toString().padLeft(2, '0')}:${rec.clockIn!.minute.toString().padLeft(2, '0')}' : '--:--';
    final clockOutStr = rec.clockOut != null ? '${rec.clockOut!.hour.toString().padLeft(2, '0')}:${rec.clockOut!.minute.toString().padLeft(2, '0')}' : '--:--';

    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              // Default initials avatar
              CircleAvatar(
                radius: 12.r,
                backgroundColor: AppColors.surfaceContainerHigh,
                child: Text(
                  rec.employeeName.split(' ').map((e) => e[0]).take(2).join(),
                  style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(width: AppSpacing.base),
              Text(rec.employeeName, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        DataCell(Text(rec.department)),
        DataCell(Text(formattedDate)),
        DataCell(Text(clockInStr, style: TextStyle(color: rec.status == 'Late' ? AppColors.error : AppColors.primary))),
        DataCell(Text(clockOutStr)),
        DataCell(
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: _getStatusBg(rec.status),
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              rec.status,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: _getStatusColor(rec.status),
              ),
            ),
          ),
        ),
        DataCell(
          IconButton(
            icon: const Icon(Icons.edit_note, color: AppColors.secondary),
            onPressed: () {
              final bloc = BlocProvider.of<AttendanceBloc>(context);
              showDialog(
                context: context,
                builder: (ctx) => BlocProvider.value(
                  value: bloc,
                  child: CorrectAttendanceDialog(record: rec),
                ),
              );
            },
            tooltip: 'Correction Override',
          ),
        ),
      ],
    );
  }

  Color _getStatusBg(String status) {
    switch (status) {
      case 'Present':
        return AppColors.secondaryContainer.withOpacity(0.2);
      case 'Late':
        return Colors.orange.withOpacity(0.2);
      case 'Absent':
        return AppColors.errorContainer.withOpacity(0.2);
      case 'On Leave':
        return AppColors.surfaceContainerHigh.withOpacity(0.5);
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return AppColors.onSecondaryContainer;
      case 'Late':
        return Colors.orange.shade800;
      case 'Absent':
        return AppColors.onErrorContainer;
      case 'On Leave':
        return AppColors.primary;
      default:
        return AppColors.outline;
    }
  }
}

class AddManualLogDialog extends StatefulWidget {
  const AddManualLogDialog({super.key});

  @override
  State<AddManualLogDialog> createState() => _AddManualLogDialogState();
}

class _AddManualLogDialogState extends State<AddManualLogDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedEmployeeId;
  TimeOfDay _clockIn = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _clockOut = const TimeOfDay(hour: 17, minute: 0);
  String _status = 'Present';

  @override
  void initState() {
    super.initState();
    _selectedEmployeeId = MockDatabase.employees.first.id;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Manual Attendance Entry'),
      content: SizedBox(
        width: 400.w,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppDropdown<String>(
                labelText: 'Select Employee',
                value: _selectedEmployeeId,
                items: MockDatabase.employees.map(
                  (e) => DropdownMenuItem(value: e.id, child: Text('${e.name} (${e.department})')),
                ).toList(),
                onChanged: (val) => setState(() => _selectedEmployeeId = val!),
              ),
              SizedBox(height: AppSpacing.sm),
              AppDropdown<String>(
                labelText: 'Mark Status',
                value: _status,
                items: const [
                  DropdownMenuItem(value: 'Present', child: Text('Present')),
                  DropdownMenuItem(value: 'Late', child: Text('Late')),
                  DropdownMenuItem(value: 'Absent', child: Text('Absent')),
                  DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              if (_status == 'Present' || _status == 'Late') ...[
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Clock In Time', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 4.h),
                          OutlinedButton(
                            onPressed: () async {
                              final time = await showTimePicker(context: context, initialTime: _clockIn);
                              if (time != null) setState(() => _clockIn = time);
                            },
                            child: Text('${_clockIn.hour.toString().padLeft(2, '0')}:${_clockIn.minute.toString().padLeft(2, '0')}'),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Clock Out Time', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 4.h),
                          OutlinedButton(
                            onPressed: () async {
                              final time = await showTimePicker(context: context, initialTime: _clockOut);
                              if (time != null) setState(() => _clockOut = time);
                            },
                            child: Text('${_clockOut.hour.toString().padLeft(2, '0')}:${_clockOut.minute.toString().padLeft(2, '0')}'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final emp = MockDatabase.employees.firstWhere((e) => e.id == _selectedEmployeeId);
              final hasClock = _status == 'Present' || _status == 'Late';
              final newLog = AttendanceRecord(
                id: 'att_${DateTime.now().millisecondsSinceEpoch}',
                employeeId: _selectedEmployeeId,
                employeeName: emp.name,
                department: emp.department,
                date: DateTime.now(),
                clockIn: hasClock ? _clockIn : null,
                clockOut: hasClock ? _clockOut : null,
                status: _status,
              );
              context.read<AttendanceBloc>().add(AddAttendanceRecord(newLog));
              Navigator.pop(context);
            }
          },
          child: const Text('Add Entry'),
        ),
      ],
    );
  }
}

class CorrectAttendanceDialog extends StatefulWidget {
  final AttendanceRecord record;

  const CorrectAttendanceDialog({super.key, required this.record});

  @override
  State<CorrectAttendanceDialog> createState() => _CorrectAttendanceDialogState();
}

class _CorrectAttendanceDialogState extends State<CorrectAttendanceDialog> {
  final _formKey = GlobalKey<FormState>();
  late TimeOfDay _clockIn;
  late TimeOfDay _clockOut;
  late String _status;
  final _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _clockIn = widget.record.clockIn ?? const TimeOfDay(hour: 9, minute: 0);
    _clockOut = widget.record.clockOut ?? const TimeOfDay(hour: 17, minute: 0);
    _status = widget.record.status;
    _reasonController.text = widget.record.correctionReason ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final hasClock = _status == 'Present' || _status == 'Late';

    return AlertDialog(
      title: Text('Adjust Log: ${widget.record.employeeName}'),
      content: SizedBox(
        width: 400.w,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppDropdown<String>(
                labelText: 'Adjust Status',
                value: _status,
                items: const [
                  DropdownMenuItem(value: 'Present', child: Text('Present')),
                  DropdownMenuItem(value: 'Late', child: Text('Late')),
                  DropdownMenuItem(value: 'Absent', child: Text('Absent')),
                  DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                ],
                onChanged: (val) => setState(() => _status = val!),
              ),
              if (hasClock) ...[
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Adjust Clock In', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 4.h),
                          OutlinedButton(
                            onPressed: () async {
                              final time = await showTimePicker(context: context, initialTime: _clockIn);
                              if (time != null) setState(() => _clockIn = time);
                            },
                            child: Text('${_clockIn.hour.toString().padLeft(2, '0')}:${_clockIn.minute.toString().padLeft(2, '0')}'),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Adjust Clock Out', style: TextStyle(fontWeight: FontWeight.bold)),
                          SizedBox(height: 4.h),
                          OutlinedButton(
                            onPressed: () async {
                              final time = await showTimePicker(context: context, initialTime: _clockOut);
                              if (time != null) setState(() => _clockOut = time);
                            },
                            child: Text('${_clockOut.hour.toString().padLeft(2, '0')}:${_clockOut.minute.toString().padLeft(2, '0')}'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: AppSpacing.sm),
              AppTextField(
                labelText: 'Correction Reason',
                hintText: 'e.g. Card scanner malfunction / Forgot to swipe out',
                controller: _reasonController,
                validator: (val) => val == null || val.isEmpty ? 'Reason is required for audits' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final corrected = widget.record.copyWith(
                clockIn: hasClock ? _clockIn : null,
                clockOut: hasClock ? _clockOut : null,
                status: _status,
                isCorrected: true,
                correctionReason: _reasonController.text,
              );
              context.read<AttendanceBloc>().add(UpdateAttendanceRecord(corrected));
              Navigator.pop(context);
            }
          },
          child: const Text('Apply Corrections'),
        ),
      ],
    );
  }
}
