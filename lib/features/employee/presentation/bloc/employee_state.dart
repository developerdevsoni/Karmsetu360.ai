import 'package:equatable/equatable.dart';
import '../../../../core/utils/mock_data.dart';

abstract class EmployeeState extends Equatable {
  const EmployeeState();

  @override
  List<Object?> get props => [];
}

class EmployeeInitial extends EmployeeState {}

class EmployeeLoading extends EmployeeState {}

class EmployeeLoaded extends EmployeeState {
  final List<Employee> allEmployees;
  final List<Employee> filteredEmployees;
  final String searchQuery;
  final String statusFilter;
  final String branchFilter;
  final String? successMessage;
  final String? errorMessage;

  const EmployeeLoaded({
    required this.allEmployees,
    required this.filteredEmployees,
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.branchFilter = 'All',
    this.successMessage,
    this.errorMessage,
  });

  EmployeeLoaded copyWith({
    List<Employee>? allEmployees,
    List<Employee>? filteredEmployees,
    String? searchQuery,
    String? statusFilter,
    String? branchFilter,
    String? successMessage,
    String? errorMessage,
  }) {
    return EmployeeLoaded(
      allEmployees: allEmployees ?? this.allEmployees,
      filteredEmployees: filteredEmployees ?? this.filteredEmployees,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      branchFilter: branchFilter ?? this.branchFilter,
      successMessage: successMessage, // Don't persist message on subsequent copyWith
      errorMessage: errorMessage,     // Don't persist message on subsequent copyWith
    );
  }

  @override
  List<Object?> get props => [
        allEmployees,
        filteredEmployees,
        searchQuery,
        statusFilter,
        branchFilter,
        successMessage,
        errorMessage,
      ];
}

class EmployeeError extends EmployeeState {
  final String message;
  const EmployeeError(this.message);

  @override
  List<Object?> get props => [message];
}
