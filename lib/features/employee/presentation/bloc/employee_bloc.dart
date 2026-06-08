import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/utils/mock_data.dart';
import 'employee_event.dart';
import 'employee_state.dart';

@injectable
class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  EmployeeBloc() : super(EmployeeInitial()) {
    on<LoadEmployees>(_onLoadEmployees);
    on<AddEmployeeEvent>(_onAddEmployee);
    on<UpdateEmployeeEvent>(_onUpdateEmployee);
    on<DeleteEmployeeEvent>(_onDeleteEmployee);
    on<ToggleEmployeeStatusEvent>(_onToggleEmployeeStatus);
    on<SearchEmployeesEvent>(_onSearchEmployees);
    on<FilterEmployeesEvent>(_onFilterEmployees);
  }

  void _onLoadEmployees(LoadEmployees event, Emitter<EmployeeState> emit) {
    emit(EmployeeLoading());
    try {
      final list = List<Employee>.from(MockDatabase.employees);
      emit(EmployeeLoaded(allEmployees: list, filteredEmployees: list));
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  void _onAddEmployee(AddEmployeeEvent event, Emitter<EmployeeState> emit) {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      MockDatabase.employees.add(event.employee);
      
      final updatedList = List<Employee>.from(MockDatabase.employees);
      final filtered = _applyFilters(
        updatedList,
        currentState.searchQuery,
        currentState.statusFilter,
        currentState.branchFilter,
      );

      emit(currentState.copyWith(
        allEmployees: updatedList,
        filteredEmployees: filtered,
      ));
    }
  }

  void _onUpdateEmployee(UpdateEmployeeEvent event, Emitter<EmployeeState> emit) {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      final idx = MockDatabase.employees.indexWhere((e) => e.id == event.employee.id);
      if (idx != -1) {
        MockDatabase.employees[idx] = event.employee;
      }

      final updatedList = List<Employee>.from(MockDatabase.employees);
      final filtered = _applyFilters(
        updatedList,
        currentState.searchQuery,
        currentState.statusFilter,
        currentState.branchFilter,
      );

      emit(currentState.copyWith(
        allEmployees: updatedList,
        filteredEmployees: filtered,
      ));
    }
  }

  void _onDeleteEmployee(DeleteEmployeeEvent event, Emitter<EmployeeState> emit) {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      MockDatabase.employees.removeWhere((e) => e.id == event.employeeId);

      final updatedList = List<Employee>.from(MockDatabase.employees);
      final filtered = _applyFilters(
        updatedList,
        currentState.searchQuery,
        currentState.statusFilter,
        currentState.branchFilter,
      );

      emit(currentState.copyWith(
        allEmployees: updatedList,
        filteredEmployees: filtered,
      ));
    }
  }

  void _onToggleEmployeeStatus(ToggleEmployeeStatusEvent event, Emitter<EmployeeState> emit) {
    if (state is EmployeeLoaded) {
      final currentState = state as EmployeeLoaded;
      final idx = MockDatabase.employees.indexWhere((e) => e.id == event.employeeId);
      if (idx != -1) {
        final emp = MockDatabase.employees[idx];
        MockDatabase.employees[idx] = emp.copyWith(
          status: emp.status == 'Active' ? 'Disabled' : 'Active',
        );
      }

      final updatedList = List<Employee>.from(MockDatabase.employees);
      final filtered = _applyFilters(
        updatedList,
        currentState.searchQuery,
        currentState.statusFilter,
        currentState.branchFilter,
      );

      emit(currentState.copyWith(
        allEmployees: updatedList,
        filteredEmployees: filtered,
      ));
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
