import 'package:equatable/equatable.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasks extends TaskEvent {}

class CreateTask extends TaskEvent {
  final String employeeId;
  final String title;
  final String? description;
  final DateTime? dueDate;

  const CreateTask({
    required this.employeeId,
    required this.title,
    this.description,
    this.dueDate,
  });

  @override
  List<Object?> get props => [employeeId, title, description, dueDate];
}

class UpdateTaskStatus extends TaskEvent {
  final String taskId;
  final String status;

  const UpdateTaskStatus({
    required this.taskId,
    required this.status,
  });

  @override
  List<Object?> get props => [taskId, status];
}

class DeleteTask extends TaskEvent {
  final String taskId;

  const DeleteTask({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class ChangeFilter extends TaskEvent {
  final String filter;

  const ChangeFilter(this.filter);

  @override
  List<Object?> get props => [filter];
}
