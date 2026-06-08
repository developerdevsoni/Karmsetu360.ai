import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../data/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _repository;

  TaskBloc(this._repository) : super(const TaskState()) {
    on<LoadTasks>(_onLoadTasks);
    on<CreateTask>(_onCreateTask);
    on<UpdateTaskStatus>(_onUpdateTaskStatus);
    on<DeleteTask>(_onDeleteTask);
    on<ChangeFilter>(_onChangeFilter);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null, successMessage: () => null));
    try {
      final tasks = await _repository.getTasks(status: state.statusFilter);
      final employees = await _repository.getEmployees();
      emit(state.copyWith(
        tasks: tasks,
        employees: employees,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: () => e.toString(),
      ));
    }
  }

  Future<void> _onCreateTask(CreateTask event, Emitter<TaskState> emit) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: () => null, successMessage: () => null));
    try {
      await _repository.createTask(
        employeeId: event.employeeId,
        title: event.title,
        description: event.description,
        dueDate: event.dueDate,
      );
      // Reload current tasks list after creating
      final tasks = await _repository.getTasks(status: state.statusFilter);
      emit(state.copyWith(
        tasks: tasks,
        isSubmitting: false,
        successMessage: () => 'Task assigned successfully',
      ));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: () => e.toString(),
      ));
    }
  }

  Future<void> _onUpdateTaskStatus(UpdateTaskStatus event, Emitter<TaskState> emit) async {
    emit(state.copyWith(errorMessage: () => null, successMessage: () => null));
    try {
      await _repository.updateTaskStatus(taskId: event.taskId, status: event.status);
      // Reload current tasks list
      final tasks = await _repository.getTasks(status: state.statusFilter);
      emit(state.copyWith(
        tasks: tasks,
        successMessage: () => 'Task status updated to ${event.status.toLowerCase().replaceAll('_', ' ')}',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: () => e.toString(),
      ));
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    emit(state.copyWith(errorMessage: () => null, successMessage: () => null));
    try {
      await _repository.deleteTask(taskId: event.taskId);
      // Reload current tasks list
      final tasks = await _repository.getTasks(status: state.statusFilter);
      emit(state.copyWith(
        tasks: tasks,
        successMessage: () => 'Task deleted successfully',
      ));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: () => e.toString(),
      ));
    }
  }

  void _onChangeFilter(ChangeFilter event, Emitter<TaskState> emit) async {
    emit(state.copyWith(statusFilter: event.filter, isLoading: true, errorMessage: () => null, successMessage: () => null));
    try {
      final tasks = await _repository.getTasks(status: event.filter);
      emit(state.copyWith(
        tasks: tasks,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: () => e.toString(),
      ));
    }
  }
}
