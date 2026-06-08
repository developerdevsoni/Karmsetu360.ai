import 'package:equatable/equatable.dart';
import '../../../../core/utils/mock_data.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadAttendanceLogs extends AttendanceEvent {}

class AddAttendanceRecord extends AttendanceEvent {
  final AttendanceRecord record;
  const AddAttendanceRecord(this.record);

  @override
  List<Object?> get props => [record];
}

class UpdateAttendanceRecord extends AttendanceEvent {
  final AttendanceRecord record;
  const UpdateAttendanceRecord(this.record);

  @override
  List<Object?> get props => [record];
}

class SearchAttendanceLogs extends AttendanceEvent {
  final String query;
  const SearchAttendanceLogs(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterAttendanceLogs extends AttendanceEvent {
  final String status; // 'All', 'Present', 'Late', 'Absent', 'On Leave'
  final String department; // 'All', 'Mathematics', etc.
  const FilterAttendanceLogs({this.status = 'All', this.department = 'All'});

  @override
  List<Object?> get props => [status, department];
}
