import 'package:injectable/injectable.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/mock_data.dart';
import '../models/task_model.dart';

@lazySingleton
class TaskRepository {
  final ApiClient _apiClient;

  // In-memory fallback database for tasks
  final List<TaskModel> _fallbackTasks = [
    TaskModel(
      id: 'task_1',
      organizationId: 'org_1',
      employeeId: 'emp_1',
      creatorId: 'emp_2',
      title: 'Prepare math course syllabus',
      description: 'Prepare detailed curriculum and syllabus for Q3 Algebra-I.',
      status: 'PENDING',
      dueDate: DateTime.now().add(const Duration(days: 3)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    TaskModel(
      id: 'task_2',
      organizationId: 'org_1',
      employeeId: 'emp_2',
      creatorId: 'emp_3',
      title: 'Audit main block accounts',
      description: 'Audit books for North Campus administrative expenses.',
      status: 'IN_PROGRESS',
      dueDate: DateTime.now().add(const Duration(days: 5)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    TaskModel(
      id: 'task_3',
      organizationId: 'org_1',
      employeeId: 'emp_3',
      creatorId: 'emp_1',
      title: 'Formulate literature contest rules',
      description: 'Outline contest guidelines for the inter-campus literature debate.',
      status: 'COMPLETED',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  TaskRepository(this._apiClient);

  Future<List<TaskModel>> getTasks({String? status}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status != 'ALL') {
        queryParams['status'] = status;
      }
      final response = await _apiClient.get('/tasks', queryParameters: queryParams);
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List;
        return data.map((json) => TaskModel.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Fallback offline
    }
    // Filter local fallback list
    if (status != null && status != 'ALL') {
      return _fallbackTasks.where((t) => t.status == status).toList();
    }
    return List.from(_fallbackTasks);
  }

  Future<TaskModel> createTask({
    required String employeeId,
    required String title,
    String? description,
    DateTime? dueDate,
  }) async {
    final payload = {
      'employeeId': employeeId,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
    };

    try {
      final response = await _apiClient.post('/tasks', data: payload);
      if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
        return TaskModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }
    } catch (_) {
      // Fallback offline
    }

    final newTask = TaskModel(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      organizationId: 'org_1',
      employeeId: employeeId,
      creatorId: 'admin_user',
      title: title,
      description: description,
      status: 'PENDING',
      dueDate: dueDate,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _fallbackTasks.insert(0, newTask);
    return newTask;
  }

  Future<TaskModel> updateTaskStatus({
    required String taskId,
    required String status,
  }) async {
    try {
      final response = await _apiClient.put('/tasks/$taskId/status', data: {'status': status});
      if (response.statusCode == 200 && response.data != null) {
        return TaskModel.fromJson(response.data['data'] as Map<String, dynamic>);
      }
    } catch (_) {
      // Fallback offline
    }

    final index = _fallbackTasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final updated = _fallbackTasks[index].copyWith(status: status, updatedAt: DateTime.now());
      _fallbackTasks[index] = updated;
      return updated;
    }
    throw Exception('Task not found');
  }

  Future<void> deleteTask({required String taskId}) async {
    try {
      await _apiClient.delete('/tasks/$taskId');
    } catch (_) {
      // Offline fallback
    }
    _fallbackTasks.removeWhere((t) => t.id == taskId);
  }

  Future<List<Employee>> getEmployees() async {
    try {
      final response = await _apiClient.get('/employees');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List;
        return data.map((json) => _parseEmployee(json as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Fallback offline
    }
    return List.from(MockDatabase.employees);
  }

  Employee _parseEmployee(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as String? ?? json['employeeId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      department: json['department'] as String? ?? 'Engineering',
      designation: json['designation'] as String? ?? 'Employee',
      email: json['email'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? 'https://lh3.googleusercontent.com/aida-public/AB6AXuAGJ-Zpz8T1yD3F2KUHVSabWOfOQrfjAOdjk7lvz-UDZ4w7u7Cf5X7-ufEPLdn2_7FiD9Amg0RUm19N6bWXCPQnI9xQGEoqt3k9JsV04THIVF1HUXm7okLIDZ4bHYdKPG-gPwWT9Im715Uvpu74LsZdqS6X2sP_Ch4IMG6mnB_zW9DC5qHdCzJ8mN3Dn0ecKFsVhvWOn1W02ZFsrrjC5IM18WrdciCCX0wIooWmrG0HLniMfi7Nq9CI6TpYfcskhYI5T3V1VgeOEVc',
      baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 3000.0,
      branchId: json['branchId'] as String? ?? '',
      shiftId: json['shiftId'] as String? ?? '',
    );
  }
}
