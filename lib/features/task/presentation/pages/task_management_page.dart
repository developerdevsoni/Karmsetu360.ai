import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/mock_data.dart' as mock;
import '../../../../shared/widgets/custom_widgets.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../../services/injection.dart';
import '../../data/models/task_model.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/assign_task_dialog.dart';

class TaskManagementPage extends StatefulWidget {
  const TaskManagementPage({super.key});

  @override
  State<TaskManagementPage> createState() => _TaskManagementPageState();
}

class _TaskManagementPageState extends State<TaskManagementPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TaskBloc>()..add(LoadTasks()),
      child: const TaskManagementView(),
    );
  }
}

class TaskManagementView extends StatelessWidget {
  const TaskManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveLayout.isMobile(context);

    return BlocConsumer<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.secondary,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Management'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAssignTaskDialog(context),
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            icon: const Icon(Icons.add_task),
            label: const Text('Assign Task'),
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              context.read<TaskBloc>().add(LoadTasks());
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(
                isMobile ? AppSpacing.marginMobile : AppSpacing.marginDesktop,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Institutional Assignments',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              'Monitor employee workloads and task completions.',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.textOnSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),

                  // Segmented Tabs / Chips for filtering
                  _buildFilterBar(context, state.statusFilter),
                  SizedBox(height: AppSpacing.md),

                  // Task List / Shimmer Loaders
                  if (state.isLoading)
                    _buildShimmerLoader()
                  else if (state.tasks.isEmpty)
                    EmptyStateWidget(
                      title: 'No Tasks Found',
                      message: state.statusFilter == 'ALL'
                          ? 'Click Assign Task to assign new workflows.'
                          : 'No tasks match this status.',
                      icon: Icons.assignment_outlined,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.tasks.length,
                      separatorBuilder: (context, index) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final task = state.tasks[index];
                        final employee = state.employees.firstWhere(
                          (emp) => emp.id == task.employeeId,
                          orElse: () => mock.Employee(
                            id: '',
                            name: 'Unknown Employee',
                            department: 'General',
                            designation: 'Staff',
                            email: '',
                            avatarUrl: '',
                            baseSalary: 0,
                            branchId: '',
                            shiftId: '',
                          ),
                        );

                        return _buildTaskCard(context, task, employee);
                      },
                    ),
                  SizedBox(height: 80.h), // Extra space for FAB
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterBar(BuildContext context, String currentFilter) {
    final filters = [
      {'label': 'All Tasks', 'value': 'ALL'},
      {'label': 'Pending', 'value': 'PENDING'},
      {'label': 'In Progress', 'value': 'IN_PROGRESS'},
      {'label': 'Completed', 'value': 'COMPLETED'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = f['value'] == currentFilter;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: ChoiceChip(
              label: Text(
                f['label']!,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.primary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surfaceContainerLow,
              onSelected: (selected) {
                if (selected) {
                  context.read<TaskBloc>().add(ChangeFilter(f['value']!));
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, TaskModel task, mock.Employee employee) {
    final isOverdue = task.status != 'COMPLETED' &&
        task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now());

    final formattedDate = task.dueDate != null
        ? DateFormat('MMM dd, yyyy').format(task.dueDate!)
        : 'No due date';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row: Title, Status Badge and Delete
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (task.description != null && task.description!.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        task.description!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.textOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Row(
                children: [
                  _buildStatusBadge(task.status),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                    iconSize: 18.sp,
                    onPressed: () {
                      _showDeleteConfirmation(context, task.id);
                    },
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 20, thickness: 0.5),

          // Row: Assigned Employee details
          Row(
            children: [
              CircleAvatar(
                radius: 16.r,
                backgroundImage: employee.avatarUrl.isNotEmpty
                    ? NetworkImage(employee.avatarUrl)
                    : null,
                backgroundColor: AppColors.surfaceContainerHigh,
                child: employee.avatarUrl.isEmpty
                    ? Icon(Icons.person, size: 16.sp, color: AppColors.outline)
                    : null,
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkSlate,
                      ),
                    ),
                    Text(
                      '${employee.designation}  •  ${employee.department}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.textOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Overdue Warning
              if (isOverdue)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.base),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 12.sp, color: AppColors.error),
                      SizedBox(width: 4.w),
                      Text(
                        'OVERDUE',
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),

          // Wrap: Due Date and Task quick transitions
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8.w,
            runSpacing: 4.h,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14.sp,
                    color: isOverdue ? AppColors.error : AppColors.textOnSurfaceVariant,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Due: $formattedDate',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                      color: isOverdue ? AppColors.error : AppColors.textOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
              // Action Transitions
              _buildTaskActions(context, task),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color textColor;

    switch (status) {
      case 'PENDING':
        color = Colors.amber.shade100;
        textColor = Colors.amber.shade900;
        break;
      case 'IN_PROGRESS':
        color = Colors.blue.shade100;
        textColor = Colors.blue.shade900;
        break;
      case 'COMPLETED':
        color = Colors.green.shade100;
        textColor = Colors.green.shade900;
        break;
      default:
        color = Colors.grey.shade200;
        textColor = Colors.grey.shade700;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildTaskActions(BuildContext context, TaskModel task) {
    if (task.status == 'PENDING') {
      return TextButton.icon(
        onPressed: () {
          context.read<TaskBloc>().add(
                UpdateTaskStatus(taskId: task.id, status: 'IN_PROGRESS'),
              );
        },
        icon: Icon(Icons.play_arrow, size: 16.sp, color: AppColors.secondary),
        label: Text(
          'Start Task',
          style: TextStyle(fontSize: 12.sp, color: AppColors.secondary, fontWeight: FontWeight.bold),
        ),
      );
    } else if (task.status == 'IN_PROGRESS') {
      return TextButton.icon(
        onPressed: () {
          context.read<TaskBloc>().add(
                UpdateTaskStatus(taskId: task.id, status: 'COMPLETED'),
              );
        },
        icon: Icon(Icons.check_circle_outline, size: 16.sp, color: Colors.green),
        label: Text(
          'Mark Complete',
          style: TextStyle(fontSize: 12.sp, color: Colors.green, fontWeight: FontWeight.bold),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildShimmerLoader() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        return const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerLoader(width: 200, height: 16),
              SizedBox(height: 8),
              ShimmerLoader(width: 300, height: 12),
              SizedBox(height: 16),
              Row(
                children: [
                  ShimmerLoader(width: 32, height: 32, borderRadius: 16),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerLoader(width: 100, height: 12),
                      SizedBox(height: 4),
                      ShimmerLoader(width: 150, height: 10),
                    ],
                  )
                ],
              )
            ],
          ),
        );
      },
    );
  }

  void _showAssignTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: context.read<TaskBloc>(),
        child: const AssignTaskDialog(),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String taskId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTask(taskId: taskId));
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
