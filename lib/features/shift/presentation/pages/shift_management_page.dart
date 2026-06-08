import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class ShiftManagementPage extends StatefulWidget {
  const ShiftManagementPage({super.key});

  @override
  State<ShiftManagementPage> createState() => _ShiftManagementPageState();
}

class _ShiftManagementPageState extends State<ShiftManagementPage> {
  final List<Shift> _shifts = List.from(MockDatabase.shifts);
  String _bulkSelectedShiftId = MockDatabase.shifts.first.id;
  String _bulkSelectedBranch = 'All';
  String _bulkSelectedDept = 'All';

  void _assignBulkShift() {
    int count = 0;
    for (int i = 0; i < MockDatabase.employees.length; i++) {
      final emp = MockDatabase.employees[i];
      final matchesBranch = _bulkSelectedBranch == 'All' || emp.branchId == _bulkSelectedBranch;
      final matchesDept = _bulkSelectedDept == 'All' || emp.department.toLowerCase() == _bulkSelectedDept.toLowerCase();

      if (matchesBranch && matchesDept) {
        MockDatabase.employees[i] = emp.copyWith(shiftId: _bulkSelectedShiftId);
        count++;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully assigned shift to $count employee(s).'),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  void _addNewShift(String name, TimeOfDay start, TimeOfDay end, String days) {
    final newShift = Shift(
      id: 'sh_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      startTime: start,
      endTime: end,
      daysOfWeek: days,
    );
    setState(() {
      _shifts.add(newShift);
      MockDatabase.shifts.add(newShift);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final depts = MockDatabase.employees.map((e) => e.department).toSet().toList();

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title block
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shift Management',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Define work schedules and distribute shifts across branches.',
                      style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                    ),
                  ],
                ),
                PrimaryButton(
                  text: 'New Shift',
                  icon: Icons.add,
                  onPressed: () => _showCreateShiftDialog(),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),

            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildShiftGrid(context),
                  SizedBox(height: AppSpacing.lg),
                  _buildBulkAssignmentPanel(context, depts),
                ],
              ),
              desktop: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: _buildShiftGrid(context),
                  ),
                  SizedBox(width: AppSpacing.gutter),
                  Expanded(
                    flex: 5,
                    child: _buildBulkAssignmentPanel(context, depts),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShiftGrid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Shift Definitions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: AppSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ResponsiveLayout.isMobile(context) ? 1 : 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 2.2,
          ),
          itemCount: _shifts.length,
          itemBuilder: (context, idx) {
            final sh = _shifts[idx];
            final startStr = '${sh.startTime.hour.toString().padLeft(2, '0')}:${sh.startTime.minute.toString().padLeft(2, '0')}';
            final endStr = '${sh.endTime.hour.toString().padLeft(2, '0')}:${sh.endTime.minute.toString().padLeft(2, '0')}';

            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sh.name,
                        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                        onPressed: () {
                          setState(() {
                            _shifts.removeAt(idx);
                            MockDatabase.shifts.removeWhere((s) => s.id == sh.id);
                          });
                        },
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(Icons.schedule, color: AppColors.secondary, size: 16.sp),
                      SizedBox(width: 6.w),
                      Text(
                        '$startStr - $endStr',
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(Icons.calendar_month, color: AppColors.textOnSurfaceVariant, size: 14.sp),
                      SizedBox(width: 6.w),
                      Text(
                        sh.daysOfWeek,
                        style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBulkAssignmentPanel(BuildContext context, List<String> depts) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bulk Shift Assignment',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2.h),
          Text(
            'Assign shift definitions to employees matching criteria.',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
          ),
          SizedBox(height: AppSpacing.md),
          AppDropdown<String>(
            labelText: 'Target Shift definition',
            value: _bulkSelectedShiftId,
            items: _shifts.map(
              (sh) => DropdownMenuItem(value: sh.id, child: Text(sh.name)),
            ).toList(),
            onChanged: (val) => setState(() => _bulkSelectedShiftId = val!),
          ),
          SizedBox(height: AppSpacing.sm),
          AppDropdown<String>(
            labelText: 'Filter Branch Target',
            value: _bulkSelectedBranch,
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Branches')),
              ...MockDatabase.branches.map(
                (b) => DropdownMenuItem(value: b.id, child: Text(b.name)),
              ),
            ],
            onChanged: (val) => setState(() => _bulkSelectedBranch = val!),
          ),
          SizedBox(height: AppSpacing.sm),
          AppDropdown<String>(
            labelText: 'Filter Department Target',
            value: _bulkSelectedDept,
            items: [
              const DropdownMenuItem(value: 'All', child: Text('All Departments')),
              ...depts.map(
                (d) => DropdownMenuItem(value: d, child: Text(d)),
              ),
            ],
            onChanged: (val) => setState(() => _bulkSelectedDept = val!),
          ),
          SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              text: 'Apply Bulk Assignment',
              icon: Icons.task_alt,
              onPressed: _assignBulkShift,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateShiftDialog() {
    final nameController = TextEditingController();
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 17, minute: 0);
    String days = 'Mon - Fri';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Text('Define New Shift'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                labelText: 'Shift Name',
                hintText: 'e.g. Night Lab Shift',
                controller: nameController,
              ),
              SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Start Time', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4.h),
                        OutlinedButton(
                          onPressed: () async {
                            final time = await showTimePicker(context: context, initialTime: start);
                            if (time != null) setDlgState(() => start = time);
                          },
                          child: Text('${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('End Time', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4.h),
                        OutlinedButton(
                          onPressed: () async {
                            final time = await showTimePicker(context: context, initialTime: end);
                            if (time != null) setDlgState(() => end = time);
                          },
                          child: Text('${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              AppDropdown<String>(
                labelText: 'Active Days Of Week',
                value: days,
                items: const [
                  DropdownMenuItem(value: 'Mon - Fri', child: Text('Mon - Fri')),
                  DropdownMenuItem(value: 'Mon - Sat', child: Text('Mon - Sat')),
                  DropdownMenuItem(value: 'Sat - Sun', child: Text('Sat - Sun')),
                  DropdownMenuItem(value: 'All Week', child: Text('All Week')),
                ],
                onChanged: (val) => setDlgState(() => days = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  _addNewShift(nameController.text, start, end, days);
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
