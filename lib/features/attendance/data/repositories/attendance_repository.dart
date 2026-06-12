import 'package:flutter/material.dart' show TimeOfDay;
import 'package:injectable/injectable.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/mock_data.dart';

@lazySingleton
class AttendanceRepository {
  final ApiClient _apiClient;

  AttendanceRepository(this._apiClient);

  Future<List<AttendanceRecord>> getLogs() async {
    try {
      final response = await _apiClient.get('/attendance/logs');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List;
        return data.map((json) => _parseRecord(json as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Fallback offline
    }
    return List.from(MockDatabase.attendanceRecords);
  }

  Future<AttendanceRecord> processCorrection(
    String attendanceId,
    String action,
    String comments,
  ) async {
    try {
      final response = await _apiClient.put(
        '/attendance/correction/process',
        data: {
          'attendanceId': attendanceId,
          'action': action,
          'comments': comments,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        return _parseRecord(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }

    // Fallback offline
    final idx = MockDatabase.attendanceRecords.indexWhere((r) => r.id == attendanceId);
    if (idx != -1) {
      final rec = MockDatabase.attendanceRecords[idx];
      final statusMap = {
        'APPROVED': 'Present',
        'REJECTED': rec.status,
      };
      final updated = rec.copyWith(
        status: statusMap[action] ?? rec.status,
      );
      MockDatabase.attendanceRecords[idx] = updated;
      return updated;
    }
    throw Exception('Record not found');
  }

  AttendanceRecord _parseRecord(Map<String, dynamic> json) {
    final employeeVal = json['employee'] as Map<String, dynamic>?;
    final userVal = employeeVal != null ? employeeVal['user'] as Map<String, dynamic>? : null;
    final String employeeName = userVal != null
        ? (userVal['name'] as String? ?? '')
        : (json['employeeName'] as String? ?? '');
    final String dept = employeeVal != null
        ? (employeeVal['department'] as String? ?? 'General')
        : (json['department'] as String? ?? 'General');
    
    final dateStr = json['date'] as String? ?? '';
    final date = dateStr.isNotEmpty ? DateTime.parse(dateStr) : DateTime.now();

    final status = json['status'] as String? ?? 'ABSENT';
    final String mappedStatus;
    switch (status) {
      case 'PRESENT':
        mappedStatus = 'Present';
        break;
      case 'LATE':
        mappedStatus = 'Late';
        break;
      case 'ABSENT':
        mappedStatus = 'Absent';
        break;
      case 'ON_LEAVE':
        mappedStatus = 'On Leave';
        break;
      default:
        mappedStatus = status;
    }

    final checkInStr = json['checkIn'] as String?;
    final checkOutStr = json['checkOut'] as String?;
    final checkInDateTime = checkInStr != null ? DateTime.parse(checkInStr) : null;
    final checkOutDateTime = checkOutStr != null ? DateTime.parse(checkOutStr) : null;
    final clockIn = checkInDateTime != null ? TimeOfDay.fromDateTime(checkInDateTime) : null;
    final clockOut = checkOutDateTime != null ? TimeOfDay.fromDateTime(checkOutDateTime) : null;

    final correctionsList = json['corrections'] as List?;
    bool isCorrected = false;
    String? correctionReason;
    if (correctionsList != null && correctionsList.isNotEmpty) {
      final latest = correctionsList.last as Map<String, dynamic>?;
      if (latest != null) {
        correctionReason = latest['notes'] as String?;
        isCorrected = latest['status'] == 'PENDING';
      }
    }

    return AttendanceRecord(
      id: json['id'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employeeName: employeeName,
      department: dept,
      date: date,
      status: mappedStatus,
      clockIn: clockIn,
      clockOut: clockOut,
      isCorrected: isCorrected,
      correctionReason: correctionReason,
    );
  }
}
