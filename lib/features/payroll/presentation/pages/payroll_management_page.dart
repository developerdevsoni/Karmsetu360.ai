import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../utils/pdf_generator.dart';

class PayrollManagementPage extends StatefulWidget {
  const PayrollManagementPage({super.key});

  @override
  State<PayrollManagementPage> createState() => _PayrollManagementPageState();
}

class _PayrollManagementPageState extends State<PayrollManagementPage> {
  final List<Employee> _employees = List.from(MockDatabase.employees);
  String _selectedBranch = 'All';

  // Helper calculation details
  Map<String, double> _calculateSalaryDetails(Employee emp) {
    final base = emp.baseSalary;
    
    // Performers get bonuses
    final bonus = emp.rating >= 4.8 ? base * 0.10 : 0.0; 
    
    // Fixed mock metrics for calculation demo
    const incentives = 150.00;
    const overtime = 120.00;
    
    // Deductions calculated based on status/history
    final latePenalties = emp.rating < 4.5 ? 2 * MockDatabase.latePenalty : 0.0;
    
    // Sick leave deductions if they exceed policies (simulating 1 unpaid leave)
    final unpaidLeaveDeductions = emp.status == 'Disabled' ? 3 * MockDatabase.leaveDeductionRate : 0.0;
    
    final totalDeductions = latePenalties + unpaidLeaveDeductions;
    final netSalary = base + bonus + incentives + overtime - totalDeductions;

    return {
      'base': base,
      'bonus': bonus,
      'incentives': incentives,
      'overtime': overtime,
      'latePenalties': latePenalties,
      'unpaidLeaves': unpaidLeaveDeductions,
      'deductions': totalDeductions,
      'net': netSalary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    // Apply branch filter
    final filteredEmployees = _employees.where((e) {
      return _selectedBranch == 'All' || e.branchId == _selectedBranch;
    }).toList();

    // Total monthly disbursements
    final totalMonthlyPayroll = filteredEmployees.fold<double>(
      0, (sum, emp) => sum + _calculateSalaryDetails(emp)['net']!,
    );

    return Scaffold(
      body: SingleChildScrollView(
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
                      'Payroll Management',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Automate institutional salary disbursement and generation of payslips.',
                      style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppRadius.base),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedBranch,
                    underline: const SizedBox(),
                    style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.bold),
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
            SizedBox(height: AppSpacing.lg),

            // Top Payroll Stats
            AppCard(
              color: AppColors.primaryContainer,
              child: Row(
                children: [
                  Icon(Icons.monetization_on_outlined, color: AppColors.secondaryContainer, size: 40.sp),
                  SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL MONTHLY DISBURSEMENTS',
                        style: TextStyle(fontSize: 10.sp, color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                      ),
                      Text(
                        '\$${totalMonthlyPayroll.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Employee Payroll List
            Text(
              'Employee Payroll List',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: AppSpacing.sm),

            // Table Wrapper
            AppCard(
              padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: isMobile ? 32.w : 64.w,
                  columns: const [
                    DataColumn(label: Text('Employee')),
                    DataColumn(label: Text('Department')),
                    DataColumn(label: Text('Base Salary')),
                    DataColumn(label: Text('Allowances')),
                    DataColumn(label: Text('Deductions')),
                    DataColumn(label: Text('Net Salary')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: filteredEmployees.map((emp) {
                    final calc = _calculateSalaryDetails(emp);
                    final allowances = calc['bonus']! + calc['incentives']! + calc['overtime']!;
                    final baseFormatted = '\$${calc['base']!.toStringAsFixed(2)}';
                    final allowancesFormatted = '+\$${allowances.toStringAsFixed(2)}';
                    final deductionsFormatted = '-\$${calc['deductions']!.toStringAsFixed(2)}';
                    final netFormatted = '\$${calc['net']!.toStringAsFixed(2)}';

                    return DataRow(
                      cells: [
                        DataCell(
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 12.r,
                                backgroundImage: NetworkImage(emp.avatarUrl),
                              ),
                              SizedBox(width: AppSpacing.base),
                              Text(emp.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        DataCell(Text(emp.department)),
                        DataCell(Text(baseFormatted)),
                        DataCell(Text(allowancesFormatted, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600))),
                        DataCell(Text(deductionsFormatted, style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w600))),
                        DataCell(Text(netFormatted, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary))),
                        DataCell(
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.visibility_outlined, color: AppColors.secondary),
                                onPressed: () => _showPayslipBreakdown(emp, calc),
                                tooltip: 'View Breakdown',
                              ),
                              IconButton(
                                icon: const Icon(Icons.download_for_offline_outlined, color: AppColors.primary),
                                onPressed: () async {
                                  // Call PDF generator helper
                                  await PdfGenerator.generateAndSavePayslip(emp, calc);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Payslip PDF generated successfully!')),
                                    );
                                  }
                                },
                                tooltip: 'Export PDF Payslip',
                              ),
                            ],
                          ),
                        ),
                      ],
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

  void _showPayslipBreakdown(Employee emp, Map<String, double> calc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Payslip Breakdown: ${emp.name}'),
        content: SizedBox(
          width: 400.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBreakdownRow('Base Salary', calc['base']!),
              _buildBreakdownRow('Performance Bonus', calc['bonus']!, isPositive: true),
              _buildBreakdownRow('General Incentives', calc['incentives']!, isPositive: true),
              _buildBreakdownRow('Overtime Pay', calc['overtime']!, isPositive: true),
              const Divider(),
              _buildBreakdownRow('Late Swiping Penalties', calc['latePenalties']!, isNegative: true),
              _buildBreakdownRow('Unpaid Leaves Deductions', calc['unpaidLeaves']!, isNegative: true),
              const Divider(),
              _buildBreakdownRow('Net Salary (Disbursed)', calc['net']!, isBold: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await PdfGenerator.generateAndSavePayslip(emp, calc);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payslip PDF generated successfully!')),
                );
              }
            },
            icon: const Icon(Icons.download),
            label: const Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String title, double amount, {bool isPositive = false, bool isNegative = false, bool isBold = false}) {
    String prefix = '';
    Color color = AppColors.primary;
    if (isPositive && amount > 0) {
      prefix = '+';
      color = Colors.green;
    }
    if (isNegative && amount > 0) {
      prefix = '-';
      color = AppColors.error;
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 14.sp : 13.sp,
            ),
          ),
          Text(
            '$prefix\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
              fontSize: isBold ? 14.sp : 13.sp,
            ),
          ),
        ],
      ),
    );
  }
}
