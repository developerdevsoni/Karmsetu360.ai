import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';

class BranchPage extends StatefulWidget {
  const BranchPage({super.key});

  @override
  State<BranchPage> createState() => _BranchPageState();
}

class _BranchPageState extends State<BranchPage> {
  final List<Branch> _branches = List.from(MockDatabase.branches);

  void _addBranch(String name, String code, String address, int employees) {
    final newBranch = Branch(
      id: 'br_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      code: code,
      address: address,
      totalEmployees: employees,
    );
    setState(() {
      _branches.add(newBranch);
      MockDatabase.branches.add(newBranch);
    });
  }

  void _deleteBranch(String id) {
    setState(() {
      _branches.removeWhere((b) => b.id == id);
      MockDatabase.branches.removeWhere((b) => b.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Branch Management'),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Institutional Campus Units',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                PrimaryButton(
                  text: 'Add Campus',
                  icon: Icons.add,
                  onPressed: _showAddBranchDialog,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),

            if (_branches.isEmpty)
              const EmptyStateWidget(
                title: 'No Campuses Listed',
                message: 'Add active multi-branch details to monitor workforce divisions.',
                icon: Icons.account_balance,
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 1 : 3,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.8,
                ),
                itemCount: _branches.length,
                itemBuilder: (context, idx) {
                  final br = _branches[idx];

                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              br.name,
                              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error),
                              onPressed: () => _deleteBranch(br.id),
                            ),
                          ],
                        ),
                        Text(
                          'Code: ${br.code}',
                          style: TextStyle(fontSize: 12.sp, color: AppColors.outline, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, color: AppColors.textOnSurfaceVariant, size: 14.sp),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                br.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Icon(Icons.group_outlined, color: AppColors.secondary, size: 14.sp),
                            SizedBox(width: 4.w),
                            Text(
                              '${br.totalEmployees} Staff members',
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAddBranchDialog() {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final addressController = TextEditingController();
    final staffController = TextEditingController(text: '10');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Institutional Unit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              labelText: 'Campus Name',
              hintText: 'e.g. West Campus',
              controller: nameController,
            ),
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    labelText: 'Branch Code',
                    hintText: 'e.g. WC-06',
                    controller: codeController,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    labelText: 'Staff Strength',
                    hintText: 'e.g. 15',
                    controller: staffController,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            AppTextField(
              labelText: 'Physical Address',
              hintText: 'e.g. 500 West Blvd, Metro',
              controller: addressController,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && codeController.text.isNotEmpty) {
                final count = int.tryParse(staffController.text) ?? 10;
                _addBranch(nameController.text, codeController.text, addressController.text, count);
                Navigator.pop(context);
              }
            },
            child: const Text('Add Branch'),
          ),
        ],
      ),
    );
  }
}
