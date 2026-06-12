import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../../services/injection.dart';
import '../bloc/employee_bloc.dart';
import '../bloc/employee_event.dart';
import '../bloc/employee_state.dart';

class EmployeeDirectoryPage extends StatelessWidget {
  const EmployeeDirectoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EmployeeBloc>()..add(LoadEmployees()),
      child: Scaffold(
        body: BlocListener<EmployeeBloc, EmployeeState>(
          listener: (context, state) {
            if (state is EmployeeLoaded) {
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
          child: const EmployeeDirectoryView(),
        ),
        floatingActionButton: ResponsiveLayout.isMobile(context)
            ? BlocBuilder<EmployeeBloc, EmployeeState>(
                builder: (context, state) {
                  return FloatingActionButton.extended(
                    onPressed: () => _showAddEditDialog(context),
                    backgroundColor: AppColors.primary,
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: Text('Add Employee', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
                  );
                },
              )
            : null,
      ),
    );
  }

  void _showAddEditDialog(BuildContext context, [Employee? employee]) {
    final bloc = BlocProvider.of<EmployeeBloc>(context);
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: AddEditEmployeeDialog(employee: employee),
      ),
    );
  }
}

class EmployeeDirectoryView extends StatelessWidget {
  const EmployeeDirectoryView({super.key});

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
                    'Employee Directory',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Manage profiles, roles, and branch deployments.',
                    style: TextStyle(fontSize: 12.sp, color: AppColors.textOnSurfaceVariant),
                  ),
                ],
              ),
              if (!isMobile)
                PrimaryButton(
                  text: 'Add Employee',
                  icon: Icons.add,
                  onPressed: () => _showAddEditDialog(context),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),

          // Search and Filters bar
          _buildFilterBar(context),
          SizedBox(height: AppSpacing.md),

          // Grid / List View
          Expanded(
            child: BlocBuilder<EmployeeBloc, EmployeeState>(
              builder: (context, state) {
                if (state is EmployeeLoading) {
                  return const LoadingWidget();
                } else if (state is EmployeeLoaded) {
                  final list = state.filteredEmployees;
                  if (list.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No Employees Found',
                      message: 'Try clearing your search query or filters.',
                    );
                  }

                  return ResponsiveLayout(
                    mobile: ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) => _buildEmployeeCard(context, list[index]),
                    ),
                    desktop: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.isTablet(context) ? 2 : 3,
                        crossAxisSpacing: AppSpacing.gutter,
                        mainAxisSpacing: AppSpacing.gutter,
                        childAspectRatio: 1.45,
                      ),
                      itemCount: list.length,
                      itemBuilder: (context, index) => _buildEmployeeCard(context, list[index]),
                    ),
                  );
                } else if (state is EmployeeError) {
                  return ErrorStateWidget(
                    message: state.message,
                    onRetry: () => context.read<EmployeeBloc>().add(LoadEmployees()),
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

  void _showAddEditDialog(BuildContext context, [Employee? employee]) {
    final bloc = BlocProvider.of<EmployeeBloc>(context);
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: bloc,
        child: AddEditEmployeeDialog(employee: employee),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    final bloc = context.read<EmployeeBloc>();

    return BlocBuilder<EmployeeBloc, EmployeeState>(
      builder: (context, state) {
        final currentStatus = state is EmployeeLoaded ? state.statusFilter : 'All';
        final currentBranch = state is EmployeeLoaded ? state.branchFilter : 'All';

        return ResponsiveLayout(
          mobile: Column(
            children: [
              TextField(
                onChanged: (val) => bloc.add(SearchEmployeesEvent(val)),
                style: TextStyle(fontSize: 14.sp),
                decoration: InputDecoration(
                  hintText: 'Search by name or department...',
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(context, label: 'All', value: 'All', selectedValue: currentStatus),
                    SizedBox(width: 8.w),
                    _buildFilterChip(context, label: 'Active', value: 'Active', selectedValue: currentStatus),
                    SizedBox(width: 8.w),
                    _buildFilterChip(context, label: 'Disabled', value: 'Disabled', selectedValue: currentStatus),
                    SizedBox(width: 16.w),
                    // Branch Selector
                    _buildBranchDropdown(context, currentBranch),
                  ],
                ),
              ),
            ],
          ),
          desktop: Row(
            children: [
              Expanded(
                flex: 4,
                child: TextField(
                  onChanged: (val) => bloc.add(SearchEmployeesEvent(val)),
                  style: TextStyle(fontSize: 14.sp),
                  decoration: const InputDecoration(
                    hintText: 'Search by name, department, or designation...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Row(
                children: [
                  _buildFilterChip(context, label: 'All Employees', value: 'All', selectedValue: currentStatus),
                  SizedBox(width: 8.w),
                  _buildFilterChip(context, label: 'Active Only', value: 'Active', selectedValue: currentStatus),
                  SizedBox(width: 8.w),
                  _buildFilterChip(context, label: 'Disabled', value: 'Disabled', selectedValue: currentStatus),
                ],
              ),
              SizedBox(width: AppSpacing.md),
              _buildBranchDropdown(context, currentBranch),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(BuildContext context, {required String label, required String value, required String selectedValue}) {
    final isSelected = value == selectedValue;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.onSecondaryContainer : AppColors.textOnSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12.sp,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.secondaryContainer,
      backgroundColor: AppColors.surfaceContainerLow,
      onSelected: (_) {
        final bloc = context.read<EmployeeBloc>();
        if (bloc.state is EmployeeLoaded) {
          final s = bloc.state as EmployeeLoaded;
          bloc.add(FilterEmployeesEvent(status: value, branchId: s.branchFilter));
        }
      },
    );
  }

  Widget _buildBranchDropdown(BuildContext context, String selectedBranch) {
    final bloc = context.read<EmployeeBloc>();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.base),
      ),
      child: DropdownButton<String>(
        value: selectedBranch,
        underline: const SizedBox(),
        style: TextStyle(fontSize: 12.sp, color: AppColors.primary, fontWeight: FontWeight.bold),
        items: [
          const DropdownMenuItem(value: 'All', child: Text('All Branches')),
          ...MockDatabase.branches.map(
            (br) => DropdownMenuItem(value: br.id, child: Text(br.name)),
          ),
        ],
        onChanged: (val) {
          if (bloc.state is EmployeeLoaded && val != null) {
            final s = bloc.state as EmployeeLoaded;
            bloc.add(FilterEmployeesEvent(status: s.statusFilter, branchId: val));
          }
        },
      ),
    );
  }

  Widget _buildEmployeeCard(BuildContext context, Employee emp) {
    final bloc = context.read<EmployeeBloc>();
    final branchName = MockDatabase.branches.firstWhere((b) => b.id == emp.branchId, orElse: () => Branch(id: '', name: 'Unknown', code: '', address: '')).name;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24.r,
                backgroundImage: NetworkImage(emp.avatarUrl),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      emp.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Text(
                      emp.designation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w600, color: AppColors.textOnSurfaceVariant, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (action) {
                  if (action == 'edit') {
                    _showAddEditDialog(context, emp);
                  } else if (action == 'toggle') {
                    bloc.add(ToggleEmployeeStatusEvent(emp.id));
                  } else if (action == 'delete') {
                    _showConfirmDelete(context, emp);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit Profile')),
                  PopupMenuItem(value: 'toggle', child: Text(emp.status == 'Active' ? 'Disable Account' : 'Enable Account')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete Employee', style: TextStyle(color: Colors.red))),
                ],
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DEPARTMENT', style: TextStyle(fontSize: 9.sp, color: AppColors.outline)),
                        Text(emp.department, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('BRANCH', style: TextStyle(fontSize: 9.sp, color: AppColors.outline)),
                        Text(branchName, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: emp.status == 'Active'
                            ? AppColors.secondaryContainer.withOpacity(0.2)
                            : AppColors.errorContainer.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        emp.status,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: emp.status == 'Active' ? AppColors.onSecondaryContainer : AppColors.onErrorContainer,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.star, color: AppColors.secondary, size: 14.sp),
                        SizedBox(width: 2.w),
                        Text('${emp.rating}', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConfirmDelete(BuildContext context, Employee emp) {
    final bloc = context.read<EmployeeBloc>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Employee?'),
        content: Text('Are you sure you want to delete ${emp.name}? This action is permanent.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              bloc.add(DeleteEmployeeEvent(emp.id));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class AddEditEmployeeDialog extends StatefulWidget {
  final Employee? employee;

  const AddEditEmployeeDialog({super.key, this.employee});

  @override
  State<AddEditEmployeeDialog> createState() => _AddEditEmployeeDialogState();
}

class _AddEditEmployeeDialogState extends State<AddEditEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _deptController;
  late final TextEditingController _desigController;
  late final TextEditingController _salaryController;
  late String _selectedBranch;
  late String _selectedShift;

  @override
  void initState() {
    super.initState();
    final emp = widget.employee;
    _nameController = TextEditingController(text: emp?.name ?? '');
    _emailController = TextEditingController(text: emp?.email ?? '');
    _deptController = TextEditingController(text: emp?.department ?? '');
    _desigController = TextEditingController(text: emp?.designation ?? '');
    _salaryController = TextEditingController(text: emp?.baseSalary.toString() ?? '3000.00');
    _selectedBranch = emp?.branchId ?? MockDatabase.branches.first.id;
    _selectedShift = emp?.shiftId ?? MockDatabase.shifts.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.employee != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Employee Profile' : 'Onboard New Employee'),
      content: SizedBox(
        width: 450.w,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  labelText: 'Full Name',
                  hintText: 'e.g. John Doe',
                  controller: _nameController,
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                SizedBox(height: AppSpacing.sm),
                AppTextField(
                  labelText: 'Email Address',
                  hintText: 'e.g. john.d@karmsetu.com',
                  controller: _emailController,
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        labelText: 'Department',
                        hintText: 'e.g. Science',
                        controller: _deptController,
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppTextField(
                        labelText: 'Designation',
                        hintText: 'e.g. Lecturer',
                        controller: _desigController,
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        labelText: 'Base Salary',
                        hintText: 'e.g. 3500.00',
                        controller: _salaryController,
                        validator: (val) => val == null || double.tryParse(val) == null ? 'Invalid salary' : null,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppDropdown<String>(
                        labelText: 'Branch',
                        value: _selectedBranch,
                        items: MockDatabase.branches.map(
                          (br) => DropdownMenuItem(value: br.id, child: Text(br.name)),
                        ).toList(),
                        onChanged: (val) => setState(() => _selectedBranch = val!),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                AppDropdown<String>(
                  labelText: 'Shift Assignment',
                  value: _selectedShift,
                  items: MockDatabase.shifts.map(
                    (sh) => DropdownMenuItem(value: sh.id, child: Text('${sh.name} (${sh.daysOfWeek})')),
                  ).toList(),
                  onChanged: (val) => setState(() => _selectedShift = val!),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final salary = double.parse(_salaryController.text);
              final newOrUpdated = Employee(
                id: widget.employee?.id ?? 'emp_${DateTime.now().millisecondsSinceEpoch}',
                name: _nameController.text,
                email: _emailController.text,
                department: _deptController.text,
                designation: _desigController.text,
                baseSalary: salary,
                rating: widget.employee?.rating ?? 4.5,
                status: widget.employee?.status ?? 'Active',
                branchId: _selectedBranch,
                shiftId: _selectedShift,
                avatarUrl: widget.employee?.avatarUrl ?? 'https://lh3.googleusercontent.com/aida-public/AB6AXuDJkqDVx3ts0YJhZhp83kG6a5l92pVgg6XyCXvAkvkA0VT-YYiAqp6kppG4bjOPqi7VB7fLoOZQAdlQoA_Os31JueL9o9gNjpflcjr30DTpSu72MuwW-Hze08jK8PjoJ6lp-rHtggoB8V19cMYCYjTs1oUDV5q-q_9MGsBXXgwyDeP4v1OtY0TbUbz9Fuyo5C9mIisOyRapnYKDe7mfK4TenJfJl-EQpSzY3sahGtBxEtn378XkPE8qr7HRIU9auvelvz7hfAI8qV4',
              );

              final bloc = context.read<EmployeeBloc>();
              if (isEdit) {
                bloc.add(UpdateEmployeeEvent(newOrUpdated));
              } else {
                bloc.add(AddEmployeeEvent(newOrUpdated));
              }
              Navigator.pop(context);
            }
          },
          child: Text(isEdit ? 'Save Changes' : 'Add Employee'),
        ),
      ],
    );
  }
}
