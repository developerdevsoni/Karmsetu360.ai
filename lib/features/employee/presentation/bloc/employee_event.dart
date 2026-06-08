import 'package:equatable/equatable.dart';
import '../../../../core/utils/mock_data.dart';

abstract class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object?> get props => [];
}

class LoadEmployees extends EmployeeEvent {}

class AddEmployeeEvent extends EmployeeEvent {
  final Employee employee;
  const AddEmployeeEvent(this.employee);

  @override
  List<Object?> get props => [employee];
}

class UpdateEmployeeEvent extends EmployeeEvent {
  final Employee employee;
  const UpdateEmployeeEvent(this.employee);

  @override
  List<Object?> get props => [employee];
}

class DeleteEmployeeEvent extends EmployeeEvent {
  final String employeeId;
  const DeleteEmployeeEvent(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

class ToggleEmployeeStatusEvent extends EmployeeEvent {
  final String employeeId;
  const ToggleEmployeeStatusEvent(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

class SearchEmployeesEvent extends EmployeeEvent {
  final String query;
  const SearchEmployeesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterEmployeesEvent extends EmployeeEvent {
  final String status; // 'All', 'Active', 'Disabled'
  final String branchId; // 'All', or ID
  const FilterEmployeesEvent({this.status = 'All', this.branchId = 'All'});

  @override
  List<Object?> get props => [status, branchId];
}
