import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/utils/mock_data.dart';
import '../../data/repositories/employee_repository.dart';
import 'employee_event.dart';
import 'employee_state.dart';

@injectable
class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final EmployeeRepository _repository;

  EmployeeBloc(this._repository) : super(EmployeeInitial()) {
    on<LoadEmployees>(_onLoadEmployees);
    on<AddEmployeeEvent>(_onAddEmployee);
    on<UpdateEmployeeEvent>(_onUpdateEmployee);
    on<DeleteEmployeeEvent>(_onDeleteEmployee);
    on<ToggleEmployeeStatusEvent>(_onToggleEmployeeStatus);
    on<SearchEmployeesEvent>(_onSearchEmployees);
    on<FilterEmployeesEvent>(_onFilterEmployees);
  }

  Future<void> _onLoadEmployees(LoadEmployees event, Emitter<EmployeeState> emit) async {
    emit(EmployeeLoading());
    try {
      final list = await _repository.getEmployees();
      emit(EmployeeLoaded(allEmployees: list, filteredEmployees: list));
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> _onAddEmployee(AddEmployeeEvent event, Emitter<EmployeeState> emit) async {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      
      try {
        await _repository.createEmployee(event.employee);
        final list = await _repository.getEmployees();
        final filtered = _applyFilters(
          list,
          currentState.searchQuery,
          currentState.statusFilter,
          currentState.branchFilter,
        );

        emit(currentState.copyWith(
          allEmployees: list,
          filteredEmployees: filtered,
          successMessage: 'Employee added successfully!',
        ));
      } catch (e) {
        emit(currentState.copyWith(
          errorMessage: 'Failed to add employee: ${e.toString().replaceAll('Exception: ', '')}',
        ));
      }
    }
  }

  Future<void> _onUpdateEmployee(UpdateEmployeeEvent event, Emitter<EmployeeState> emit) async {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      
      try {
        await _repository.updateEmployee(event.employee);
        final list = await _repository.getEmployees();
        final filtered = _applyFilters(
          list,
          currentState.searchQuery,
          currentState.statusFilter,
          currentState.branchFilter,
        );

        emit(currentState.copyWith(
          allEmployees: list,
          filteredEmployees: filtered,
          successMessage: 'Employee profile updated!',
        ));
      } catch (e) {
        emit(currentState.copyWith(
          errorMessage: 'Failed to update employee: ${e.toString().replaceAll('Exception: ', '')}',
        ));
      }
    }
  }

  Future<void> _onDeleteEmployee(DeleteEmployeeEvent event, Emitter<EmployeeState> emit) async {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      
      try {
        await _repository.deleteEmployee(event.employeeId);
        final list = await _repository.getEmployees();
        final filtered = _applyFilters(
          list,
          currentState.searchQuery,
          currentState.statusFilter,
          currentState.branchFilter,
        );

        emit(currentState.copyWith(
          allEmployees: list,
          filteredEmployees: filtered,
          successMessage: 'Employee profile deleted!',
        ));
      } catch (e) {
        emit(currentState.copyWith(
          errorMessage: 'Failed to delete employee: ${e.toString().replaceAll('Exception: ', '')}',
        ));
      }
    }
  }

  Future<void> _onToggleEmployeeStatus(ToggleEmployeeStatusEvent event, Emitter<EmployeeState> emit) async {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      
      try {
        await _repository.toggleEmployeeStatus(event.employeeId);
        final list = await _repository.getEmployees();
        final filtered = _applyFilters(
          list,
          currentState.searchQuery,
          currentState.statusFilter,
          currentState.branchFilter,
        );

        emit(currentState.copyWith(
          allEmployees: list,
          filteredEmployees: filtered,
          successMessage: 'Employee status changed!',
        ));
      } catch (e) {
        emit(currentState.copyWith(
          errorMessage: 'Failed to toggle status: ${e.toString().replaceAll('Exception: ', '')}',
        ));
      }
    }
  }

  void _onSearchEmployees(SearchEmployeesEvent event, Emitter<EmployeeState> emit) {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      final filtered = _applyFilters(
        currentState.allEmployees,
        event.query,
        currentState.statusFilter,
        currentState.branchFilter,
      );
      emit(currentState.copyWith(
        searchQuery: event.query,
        filteredEmployees: filtered,
      ));
    }
  }

  void _onFilterEmployees(FilterEmployeesEvent event, Emitter<EmployeeState> emit) {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      final filtered = _applyFilters(
        currentState.allEmployees,
        currentState.searchQuery,
        event.status,
        event.branchId,
      );
      emit(currentState.copyWith(
        statusFilter: event.status,
        branchFilter: event.branchId,
        filteredEmployees: filtered,
      ));
    }
  }

  List<Employee> _applyFilters(List<Employee> list, String query, String status, String branch) {
    return list.where((emp) {
      final matchQuery = query.isEmpty ||
          emp.name.toLowerCase().contains(query.toLowerCase()) ||
          emp.department.toLowerCase().contains(query.toLowerCase()) ||
          emp.designation.toLowerCase().contains(query.toLowerCase());

      final matchStatus = status == 'All' || emp.status.toLowerCase() == status.toLowerCase();
      final matchBranch = branch == 'All' || emp.branchId == branch;

      return matchQuery && matchStatus && matchBranch;
    }).toList();
  }
}
