import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/custom_widgets.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';

class AssignTaskDialog extends StatefulWidget {
  const AssignTaskDialog({super.key});

  @override
  State<AssignTaskDialog> createState() => _AssignTaskDialogState();
}

class _AssignTaskDialogState extends State<AssignTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  
  String? _selectedEmployeeId;
  DateTime? _selectedDueDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state.successMessage == 'Task assigned successfully') {
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final employees = state.employees;

        return AlertDialog(
          title: Text(
            'Assign New Task',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          content: SizedBox(
            width: 450.w,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Employee Dropdown
                    AppDropdown<String>(
                      labelText: 'Assign To Employee',
                      value: _selectedEmployeeId,
                      items: employees.map((emp) {
                        return DropdownMenuItem<String>(
                          value: emp.id,
                          child: Text(
                            '${emp.name} (${emp.designation} - ${emp.department})',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13.sp),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedEmployeeId = val;
                        });
                      },
                    ),
                    if (_selectedEmployeeId == null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        'Please select an employee',
                        style: TextStyle(color: AppColors.error, fontSize: 11.sp),
                      ),
                    ],
                    SizedBox(height: AppSpacing.md),

                    // Task Title
                    AppTextField(
                      labelText: 'Task Title',
                      hintText: 'e.g. Audit main block accounts',
                      controller: _titleController,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Task title is required';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: AppSpacing.md),

                    // Task Description
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textOnSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        TextFormField(
                          controller: _descController,
                          maxLines: 3,
                          style: TextStyle(fontSize: 14.sp, color: AppColors.darkSlate),
                          decoration: const InputDecoration(
                            hintText: 'Provide details about the task, requirements, etc.',
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Task description is required';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.md),

                    // Due Date Picker
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Due Date',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textOnSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        InkWell(
                          onTap: () async {
                            final selected = await showDatePicker(
                              context: context,
                              initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (selected != null) {
                              setState(() {
                                _selectedDueDate = selected;
                              });
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12.h),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.outlineVariant),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _selectedDueDate == null
                                      ? 'Select a due date'
                                      : DateFormat('yyyy-MM-dd').format(_selectedDueDate!),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: _selectedDueDate == null
                                        ? AppColors.outline
                                        : AppColors.darkSlate,
                                  ),
                                ),
                                Icon(Icons.calendar_today_outlined, size: 18.sp, color: AppColors.outline),
                              ],
                            ),
                          ),
                        ),
                        if (_selectedDueDate == null) ...[
                          SizedBox(height: 4.h),
                          Text(
                            'Please select a due date',
                            style: TextStyle(color: AppColors.error, fontSize: 11.sp),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: state.isSubmitting ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: state.isSubmitting
                  ? null
                  : () {
                      if (_formKey.currentState!.validate() &&
                          _selectedEmployeeId != null &&
                          _selectedDueDate != null) {
                        context.read<TaskBloc>().add(
                              CreateTask(
                                employeeId: _selectedEmployeeId!,
                                title: _titleController.text.trim(),
                                description: _descController.text.trim(),
                                dueDate: _selectedDueDate,
                              ),
                            );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
              child: state.isSubmitting
                  ? SizedBox(
                      height: 16.w,
                      width: 16.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Assign'),
            ),
          ],
        );
      },
    );
  }
}
