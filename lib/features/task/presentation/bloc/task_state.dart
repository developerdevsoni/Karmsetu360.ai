import 'package:equatable/equatable.dart';
import '../../../../core/utils/mock_data.dart';
import '../../data/models/task_model.dart';

class TaskState extends Equatable {
  final List<TaskModel> tasks;
  final List<Employee> employees;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final String statusFilter; // 'ALL', 'PENDING', 'IN_PROGRESS', 'COMPLETED'

  const TaskState({
    this.tasks = const [],
    this.employees = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.statusFilter = 'ALL',
  });

  TaskState copyWith({
    List<TaskModel>? tasks,
    List<Employee>? employees,
    bool? isLoading,
    bool? isSubmitting,
    String? Function()? errorMessage,
    String? Function()? successMessage,
    String? statusFilter,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      employees: employees ?? this.employees,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      successMessage: successMessage != null ? successMessage() : this.successMessage,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  @override
  List<Object?> get props => [
        tasks,
        employees,
        isLoading,
        isSubmitting,
        errorMessage,
        successMessage,
        statusFilter,
      ];
}
