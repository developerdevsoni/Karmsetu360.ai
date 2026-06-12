import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../utils/excel_generator.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String _selectedReportType = 'Attendance Audit';
  String _selectedBranch = 'All';

  List<Map<String, dynamic>> _generateReportData() {
    switch (_selectedReportType) {
      case 'Attendance Audit':
        return MockDatabase.attendanceRecords.where((r) {
          if (_selectedBranch == 'All') return true;
          final emp = MockDatabase.employees.firstWhere((e) => e.id == r.employeeId, orElse: () => MockDatabase.employees.first);
          return emp.branchId == _selectedBranch;
        }).map((r) => {
          'Employee Name': r.employeeName,
          'Department': r.department,
          'Clock In': r.clockIn != null ? '${r.clockIn!.hour.toString().padLeft(2, '0')}:${r.clockIn!.minute.toString().padLeft(2, '0')}' : '--:--',
          'Clock Out': r.clockOut != null ? '${r.clockOut!.hour.toString().padLeft(2, '0')}:${r.clockOut!.minute.toString().padLeft(2, '0')}' : '--:--',
          'Status': r.status,
        }).toList();

      case 'Payroll Disbursements':
        return MockDatabase.employees.where((e) {
          return _selectedBranch == 'All' || e.branchId == _selectedBranch;
        }).map((e) {
          final bonus = e.rating >= 4.8 ? e.baseSalary * 0.10 : 0.0;
          final net = e.baseSalary + bonus + 150.0 + 120.0; // simple mock formula
          return {
            'Employee Name': e.name,
            'Department': e.department,
            'Base Salary': '\$${e.baseSalary.toStringAsFixed(2)}',
            'Allowances': '\$${(bonus + 270.0).toStringAsFixed(2)}',
            'Net Disbursed': '\$${net.toStringAsFixed(2)}',
            'Status': e.status,
          };
        }).toList();

      case 'Leaves Overview':
        return MockDatabase.leaveRequests.where((l) {
          if (_selectedBranch == 'All') return true;
          final emp = MockDatabase.employees.firstWhere((e) => e.id == l.employeeId, orElse: () => MockDatabase.employees.first);
          return emp.branchId == _selectedBranch;
        }).map((l) => {
          'Employee Name': l.employeeName,
          'Leave Type': l.leaveType,
          'Days Count': '${l.days} days',
          'Reasoning': l.reason,
          'Status': l.status,
        }).toList();

      case 'Employee Directory Summary':
      default:
        return MockDatabase.employees.where((e) {
          return _selectedBranch == 'All' || e.branchId == _selectedBranch;
        }).map((e) => {
          'Name': e.name,
          'Department': e.department,
          'Email': e.email,
          'Role': e.designation,
          'Salary Base': '\$${e.baseSalary.toStringAsFixed(2)}',
          'Status': e.status,
        }).toList();
    }
  }

  void _exportExcel() async {
    final data = _generateReportData();
    if (data.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No report records to export.')),
      );
      return;
    }
    await ExcelGenerator.generateAndSaveReport(_selectedReportType, data);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully exported Excel sheet for $_selectedReportType')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);
    final reportData = _generateReportData();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go('/more'),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Control panel
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Audit Configuration',
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  ResponsiveLayout(
                    mobile: Column(
                      children: [
                        AppDropdown<String>(
                          labelText: 'Select Report Type',
                          value: _selectedReportType,
                          items: const [
                            DropdownMenuItem(value: 'Attendance Audit', child: Text('Attendance Audit')),
                            DropdownMenuItem(value: 'Payroll Disbursements', child: Text('Payroll Disbursements')),
                            DropdownMenuItem(value: 'Leaves Overview', child: Text('Leaves Overview')),
                            DropdownMenuItem(value: 'Employee Directory Summary', child: Text('Employee Directory Summary')),
                          ],
                          onChanged: (val) => setState(() => _selectedReportType = val!),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        AppDropdown<String>(
                          labelText: 'Target Branch Campus',
                          value: _selectedBranch,
                          items: [
                            const DropdownMenuItem(value: 'All', child: Text('All Branches')),
                            ...MockDatabase.branches.map(
                              (b) => DropdownMenuItem(value: b.id, child: Text(b.name)),
                            ),
                          ],
                          onChanged: (val) => setState(() => _selectedBranch = val!),
                        ),
                      ],
                    ),
                    desktop: Row(
                      children: [
                        Expanded(
                          child: AppDropdown<String>(
                            labelText: 'Select Report Type',
                            value: _selectedReportType,
                            items: const [
                              DropdownMenuItem(value: 'Attendance Audit', child: Text('Attendance Audit')),
                              DropdownMenuItem(value: 'Payroll Disbursements', child: Text('Payroll Disbursements')),
                              DropdownMenuItem(value: 'Leaves Overview', child: Text('Leaves Overview')),
                              DropdownMenuItem(value: 'Employee Directory Summary', child: Text('Employee Directory Summary')),
                            ],
                            onChanged: (val) => setState(() => _selectedReportType = val!),
                          ),
                        ),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: AppDropdown<String>(
                            labelText: 'Target Branch Campus',
                            value: _selectedBranch,
                            items: [
                              const DropdownMenuItem(value: 'All', child: Text('All Branches')),
                              ...MockDatabase.branches.map(
                                (b) => DropdownMenuItem(value: b.id, child: Text(b.name)),
                              ),
                            ],
                            onChanged: (val) => setState(() => _selectedBranch = val!),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _exportExcel,
                        icon: const Icon(Icons.table_view),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade800,
                          foregroundColor: Colors.white,
                        ),
                        label: const Text('Export Excel Sheet'),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      PrimaryButton(
                        text: 'Print PDF Audit',
                        icon: Icons.picture_as_pdf,
                        onPressed: () {
                          // PDF print simulated toast
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Printed PDF report for $_selectedReportType successfully!')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Live Preview Card
            Text(
              'Report Live Preview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: AppSpacing.sm),

            if (reportData.isEmpty)
              const EmptyStateWidget(
                title: 'No Data Records',
                message: 'No entries matched the selected audit filters.',
              )
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: isMobile ? 32.w : 56.w,
                    columns: reportData.first.keys.map((h) => DataColumn(label: Text(h))).toList(),
                    rows: reportData.map((row) {
                      return DataRow(
                        cells: row.values.map((v) => DataCell(Text(v.toString()))).toList(),
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
