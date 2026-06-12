import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/utils/mock_data.dart';
import '../../data/repositories/attendance_repository.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

@injectable
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository _repository;

  AttendanceBloc(this._repository) : super(AttendanceInitial()) {
    on<LoadAttendanceLogs>(_onLoadAttendanceLogs);
    on<AddAttendanceRecord>(_onAddAttendance);
    on<UpdateAttendanceRecord>(_onUpdateAttendance);
    on<SearchAttendanceLogs>(_onSearchAttendance);
    on<FilterAttendanceLogs>(_onFilterAttendance);
  }

  Future<void> _onLoadAttendanceLogs(LoadAttendanceLogs event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    try {
      final list = await _repository.getLogs();
      final metrics = _calculateMetrics(list);
      emit(AttendanceLoaded(
        allRecords: list,
        filteredRecords: list,
        presentCount: metrics['present'] ?? 0,
        lateCount: metrics['late'] ?? 0,
        absentCount: metrics['absent'] ?? 0,
        leaveCount: metrics['leave'] ?? 0,
      ));
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }

  void _onAddAttendance(AddAttendanceRecord event, Emitter<AttendanceState> emit) {
    if (state is AttendanceLoaded) {
      final currentState = state as AttendanceLoaded;
      MockDatabase.attendanceRecords.add(event.record);

      final updatedList = List<AttendanceRecord>.from(MockDatabase.attendanceRecords);
      final metrics = _calculateMetrics(updatedList);
      final filtered = _applyFilters(
        updatedList,
        currentState.searchQuery,
        currentState.statusFilter,
        currentState.deptFilter,
      );

      emit(currentState.copyWith(
        allRecords: updatedList,
        filteredRecords: filtered,
        presentCount: metrics['present'],
        lateCount: metrics['late'],
        absentCount: metrics['absent'],
        leaveCount: metrics['leave'],
        successMessage: 'Attendance log added locally.',
      ));
    }
  }

  Future<void> _onUpdateAttendance(UpdateAttendanceRecord event, Emitter<AttendanceState> emit) async {
    if (state is AttendanceLoaded) {
      final currentState = state as AttendanceLoaded;
      
      try {
        await _repository.processCorrection(
          event.record.id,
          'APPROVED',
          event.record.correctionReason ?? 'Approved by Admin',
        );
        final list = await _repository.getLogs();
        final metrics = _calculateMetrics(list);
        final filtered = _applyFilters(
          list,
          currentState.searchQuery,
          currentState.statusFilter,
          currentState.deptFilter,
        );

        emit(currentState.copyWith(
          allRecords: list,
          filteredRecords: filtered,
          presentCount: metrics['present'],
          lateCount: metrics['late'],
          absentCount: metrics['absent'],
          leaveCount: metrics['leave'],
          successMessage: 'Attendance correction processed!',
        ));
      } catch (e) {
        emit(currentState.copyWith(
          errorMessage: 'Failed to process correction: ${e.toString().replaceAll('Exception: ', '')}',
        ));
      }
    }
  }

  void _onSearchAttendance(SearchAttendanceLogs event, Emitter<AttendanceState> emit) {
    if (state is AttendanceLoaded) {
      final currentState = state as AttendanceLoaded;
      final filtered = _applyFilters(
        currentState.allRecords,
        event.query,
        currentState.statusFilter,
        currentState.deptFilter,
      );
      emit(currentState.copyWith(
        searchQuery: event.query,
        filteredRecords: filtered,
      ));
    }
  }

  void _onFilterAttendance(FilterAttendanceLogs event, Emitter<AttendanceState> emit) {
    if (state is AttendanceLoaded) {
      final currentState = state as AttendanceLoaded;
      final filtered = _applyFilters(
        currentState.allRecords,
        currentState.searchQuery,
        event.status,
        event.department,
      );
      emit(currentState.copyWith(
        statusFilter: event.status,
        deptFilter: event.department,
        filteredRecords: filtered,
      ));
    }
  }

  Map<String, int> _calculateMetrics(List<AttendanceRecord> list) {
    int present = 0;
    int late = 0;
    int absent = 0;
    int leave = 0;

    for (final r in list) {
      if (r.status == 'Present') present++;
      if (r.status == 'Late') late++;
      if (r.status == 'Absent') absent++;
      if (r.status == 'On Leave') leave++;
    }

    return {
      'present': present,
      'late': late,
      'absent': absent,
      'leave': leave,
    };
  }

  List<AttendanceRecord> _applyFilters(List<AttendanceRecord> list, String query, String status, String dept) {
    return list.where((r) {
      final matchQuery = query.isEmpty ||
          r.employeeName.toLowerCase().contains(query.toLowerCase()) ||
          r.department.toLowerCase().contains(query.toLowerCase());

      final matchStatus = status == 'All' || r.status.toLowerCase() == status.toLowerCase();
      final matchDept = dept == 'All' || r.department.toLowerCase() == dept.toLowerCase();

      return matchQuery && matchStatus && matchDept;
    }).toList();
  }
}
