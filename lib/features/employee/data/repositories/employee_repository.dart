import 'package:injectable/injectable.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/mock_data.dart';

@lazySingleton
class EmployeeRepository {
  final ApiClient _apiClient;

  EmployeeRepository(this._apiClient);

  Future<List<Employee>> getEmployees() async {
    try {
      final response = await _apiClient.get('/employees');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as List;
        return data.map((json) => _parseEmployee(json as Map<String, dynamic>)).toList();
      }
    } catch (_) {
      // Fallback
    }
    return List.from(MockDatabase.employees);
  }

  Future<Employee> createEmployee(Employee employee) async {
    final payload = {
      'name': employee.name,
      'email': employee.email,
      'password': 'password123',
      'employeeId': employee.id.startsWith('emp_')
          ? 'EMP${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}'
          : employee.id,
      'mobile': '9876543210',
      'address': 'Karmsetu Office',
      'department': employee.department,
      'designation': employee.designation,
      'baseSalary': employee.baseSalary,
      'branchId': employee.branchId.isEmpty ? 'br_1' : employee.branchId,
    };

    try {
      final response = await _apiClient.post('/employees', data: payload);
      if ((response.statusCode == 200 || response.statusCode == 201) && response.data != null) {
        return _parseEmployee(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }

    // Fallback offline
    MockDatabase.employees.add(employee);
    return employee;
  }

  Future<Employee> updateEmployee(Employee employee) async {
    final payload = {
      'department': employee.department,
      'designation': employee.designation,
      'baseSalary': employee.baseSalary,
      'branchId': employee.branchId.isEmpty ? 'br_1' : employee.branchId,
    };

    try {
      final response = await _apiClient.put('/employees/${employee.id}', data: payload);
      if (response.statusCode == 200 && response.data != null) {
        return _parseEmployee(response.data['data'] as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }

    // Fallback offline
    final idx = MockDatabase.employees.indexWhere((e) => e.id == employee.id);
    if (idx != -1) {
      MockDatabase.employees[idx] = employee;
    }
    return employee;
  }

  Future<void> deleteEmployee(String employeeId) async {
    try {
      await _apiClient.delete('/employees/$employeeId');
    } catch (e) {
      rethrow;
    }
    MockDatabase.employees.removeWhere((e) => e.id == employeeId);
  }

  Future<void> toggleEmployeeStatus(String employeeId) async {
    try {
      await _apiClient.put('/employees/$employeeId/deactivate');
    } catch (e) {
      rethrow;
    }

    final idx = MockDatabase.employees.indexWhere((e) => e.id == employeeId);
    if (idx != -1) {
      final emp = MockDatabase.employees[idx];
      MockDatabase.employees[idx] = emp.copyWith(
        status: emp.status == 'Active' ? 'Disabled' : 'Active',
      );
    }
  }

  Employee _parseEmployee(Map<String, dynamic> json) {
    final userPart = json['user'] as Map<String, dynamic>?;
    final String id = json['id'] as String? ?? '';
    final String name = userPart != null ? (userPart['name'] as String? ?? '') : (json['name'] as String? ?? '');
    final String email = userPart != null ? (userPart['email'] as String? ?? '') : (json['email'] as String? ?? '');
    final String status = userPart != null ? (userPart['status'] as String? ?? 'ACTIVE') : (json['status'] as String? ?? 'ACTIVE');
    
    return Employee(
      id: id,
      name: name,
      email: email,
      department: json['department'] as String? ?? 'Engineering',
      designation: json['designation'] as String? ?? 'Employee',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 3000.0,
      branchId: json['branchId'] as String? ?? '',
      shiftId: json['shiftId'] as String? ?? '',
      status: status == 'ACTIVE' || status == 'Active' ? 'Active' : 'Disabled',
    );
  }
}
