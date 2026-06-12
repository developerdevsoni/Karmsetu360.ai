import 'package:equatable/equatable.dart';
import '../../../../core/utils/mock_data.dart';

abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceLoaded extends AttendanceState {
  final List<AttendanceRecord> allRecords;
  final List<AttendanceRecord> filteredRecords;
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;
  final String searchQuery;
  final String statusFilter;
  final String deptFilter;
  final String? successMessage;
  final String? errorMessage;

  const AttendanceLoaded({
    required this.allRecords,
    required this.filteredRecords,
    required this.presentCount,
    required this.lateCount,
    required this.absentCount,
    required this.leaveCount,
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.deptFilter = 'All',
    this.successMessage,
    this.errorMessage,
  });

  AttendanceLoaded copyWith({
    List<AttendanceRecord>? allRecords,
    List<AttendanceRecord>? filteredRecords,
    int? presentCount,
    int? lateCount,
    int? absentCount,
    int? leaveCount,
    String? searchQuery,
    String? statusFilter,
    String? deptFilter,
    String? successMessage,
    String? errorMessage,
  }) {
    return AttendanceLoaded(
      allRecords: allRecords ?? this.allRecords,
      filteredRecords: filteredRecords ?? this.filteredRecords,
      presentCount: presentCount ?? this.presentCount,
      lateCount: lateCount ?? this.lateCount,
      absentCount: absentCount ?? this.absentCount,
      leaveCount: leaveCount ?? this.leaveCount,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      deptFilter: deptFilter ?? this.deptFilter,
      successMessage: successMessage, // Reset success message on subsequent copyWith
      errorMessage: errorMessage,     // Reset error message on subsequent copyWith
    );
  }

  @override
  List<Object?> get props => [
        allRecords,
        filteredRecords,
        presentCount,
        lateCount,
        absentCount,
        leaveCount,
        searchQuery,
        statusFilter,
        deptFilter,
        successMessage,
        errorMessage,
      ];
}

class AttendanceError extends AttendanceState {
  final String message;
  const AttendanceError(this.message);

  @override
  List<Object?> get props => [message];
}
