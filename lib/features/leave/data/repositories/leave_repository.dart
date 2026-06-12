import 'package:injectable/injectable.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/mock_data.dart';

@lazySingleton
class LeaveRepository {
  final ApiClient _apiClient;

  LeaveRepository(this._apiClient);

  Future<List<LeaveRequest>> getLeaves() async {
    try {
      final response = await _apiClient.get('/leaves/logs');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List;
        return data.map((json) => _parseLeave(json as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Fallback offline
    }
    return List.from(MockDatabase.leaveRequests);
  }

  Future<LeaveRequest> processLeave(
    String leaveId,
    String action,
    String comments,
  ) async {
    try {
      final response = await _apiClient.put(
        '/leaves/process',
        data: {
          'leaveId': leaveId,
          'action': action,
          'comments': comments,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        return _parseLeave(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }

    // Fallback offline
    final idx = MockDatabase.leaveRequests.indexWhere((l) => l.id == leaveId);
    if (idx != -1) {
      final req = MockDatabase.leaveRequests[idx];
      final String mappedStatus = action == 'APPROVED' ? 'Approved' : 'Rejected';
      final updated = req.copyWith(status: mappedStatus);
      MockDatabase.leaveRequests[idx] = updated;
      return updated;
    }
    throw Exception('Leave request not found');
  }

  LeaveRequest _parseLeave(Map<String, dynamic> json) {
    final employeeVal = json['employee'] as Map<String, dynamic>?;
    final userVal = employeeVal != null ? employeeVal['user'] as Map<String, dynamic>? : null;
    final String employeeName = userVal != null
        ? (userVal['name'] as String? ?? '')
        : (json['employeeName'] as String? ?? '');
    final String designation = employeeVal != null
        ? (employeeVal['designation'] as String? ?? 'Staff')
        : (json['designation'] as String? ?? 'Staff');
    final String avatarUrl = employeeVal != null
        ? (employeeVal['avatarUrl'] as String? ?? '')
        : (json['avatarUrl'] as String? ?? '');

    final startStr = json['startDate'] as String? ?? '';
    final endStr = json['endDate'] as String? ?? '';
    final startDate = startStr.isNotEmpty ? DateTime.parse(startStr) : DateTime.now();
    final endDate = endStr.isNotEmpty ? DateTime.parse(endStr) : DateTime.now();
    
    final int days = endDate.difference(startDate).inDays + 1;

    final String status = json['status'] as String? ?? 'PENDING';
    final String mappedStatus;
    switch (status) {
      case 'APPROVED':
        mappedStatus = 'Approved';
        break;
      case 'REJECTED':
        mappedStatus = 'Rejected';
        break;
      default:
        mappedStatus = 'Pending';
    }

    final String leaveType = json['type'] as String? ?? 'Casual Leave';
    final String mappedType;
    switch (leaveType) {
      case 'SICK':
        mappedType = 'Sick Leave';
        break;
      case 'CASUAL':
        mappedType = 'Casual Leave';
        break;
      case 'UNPAID':
        mappedType = 'Unpaid';
        break;
      default:
        mappedType = leaveType;
    }

    return LeaveRequest(
      id: json['id'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employeeName: employeeName,
      designation: designation,
      avatarUrl: avatarUrl,
      startDate: startDate,
      endDate: endDate,
      days: days,
      leaveType: mappedType,
      reason: json['reason'] as String? ?? 'No reason provided',
      status: mappedStatus,
      remainingDays: json['remainingDays'] as int? ?? 12,
    );
  }
}
