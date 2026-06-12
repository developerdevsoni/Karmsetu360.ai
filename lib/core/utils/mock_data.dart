import 'package:flutter/material.dart';

// --- Domain Models ---

class Employee {
  final String id;
  final String name;
  final String department;
  final String designation;
  final String email;
  final String avatarUrl;
  final double baseSalary;
  final double rating;
  final String status; // 'Active' or 'Disabled'
  final String branchId;
  final String shiftId;

  Employee({
    required this.id,
    required this.name,
    required this.department,
    required this.designation,
    required this.email,
    required this.avatarUrl,
    required this.baseSalary,
    this.rating = 4.5,
    this.status = 'Active',
    required this.branchId,
    required this.shiftId,
  });

  Employee copyWith({
    String? id,
    String? name,
    String? department,
    String? designation,
    String? email,
    String? avatarUrl,
    double? baseSalary,
    double? rating,
    String? status,
    String? branchId,
    String? shiftId,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      baseSalary: baseSalary ?? this.baseSalary,
      rating: rating ?? this.rating,
      status: status ?? this.status,
      branchId: branchId ?? this.branchId,
      shiftId: shiftId ?? this.shiftId,
    );
  }
}

class AttendanceRecord {
  final String id;
  final String employeeId;
  final String employeeName;
  final String department;
  final DateTime date;
  final TimeOfDay? clockIn;
  final TimeOfDay? clockOut;
  final String status; // 'Present', 'Absent', 'Late', 'On Leave'
  final bool isCorrected;
  final String? correctionReason;

  AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.department,
    required this.date,
    this.clockIn,
    this.clockOut,
    required this.status,
    this.isCorrected = false,
    this.correctionReason,
  });

  AttendanceRecord copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? department,
    DateTime? date,
    TimeOfDay? clockIn,
    TimeOfDay? clockOut,
    String? status,
    bool? isCorrected,
    String? correctionReason,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      department: department ?? this.department,
      date: date ?? this.date,
      clockIn: clockIn ?? this.clockIn,
      clockOut: clockOut ?? this.clockOut,
      status: status ?? this.status,
      isCorrected: isCorrected ?? this.isCorrected,
      correctionReason: correctionReason ?? this.correctionReason,
    );
  }
}

class LeaveRequest {
  final String id;
  final String employeeId;
  final String employeeName;
  final String designation;
  final String avatarUrl;
  final String leaveType; // 'Sick Leave', 'Casual Leave', 'Unpaid'
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final String reason;
  final String status; // 'Pending', 'Approved', 'Rejected'
  final int remainingDays;

  LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.designation,
    required this.avatarUrl,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.reason,
    this.status = 'Pending',
    required this.remainingDays,
  });

  LeaveRequest copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? designation,
    String? avatarUrl,
    String? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    int? days,
    String? reason,
    String? status,
    int? remainingDays,
  }) {
    return LeaveRequest(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      designation: designation ?? this.designation,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      days: days ?? this.days,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      remainingDays: remainingDays ?? this.remainingDays,
    );
  }
}

class Shift {
  final String id;
  final String name;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String daysOfWeek; // e.g. "Mon - Fri"

  Shift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.daysOfWeek,
  });
}

class Holiday {
  final String id;
  final String name;
  final DateTime date;
  final String type; // 'National', 'Academic', 'Custom'

  Holiday({
    required this.id,
    required this.name,
    required this.date,
    required this.type,
  });
}

class Announcement {
  final String id;
  final String title;
  final String content;
  final DateTime publishDate;
  final String targetAudience; // 'All Staff', 'Teachers', 'Admin'
  final String status; // 'Published', 'Scheduled'

  Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.publishDate,
    required this.targetAudience,
    required this.status,
  });
}

class Branch {
  final String id;
  final String name;
  final String code;
  final String address;
  final int totalEmployees;

  Branch({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    this.totalEmployees = 0,
  });
}

class RecentActivity {
  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final IconData icon;

  RecentActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.icon,
  });
}

// --- Centralized Database ---

class MockDatabase {
  MockDatabase._();

  static final List<Branch> branches = [
    Branch(id: 'br_1', name: 'Main Campus', code: 'MC-01', address: '123 Ivory Road, Metro', totalEmployees: 180),
    Branch(id: 'br_2', name: 'North Campus', code: 'NC-02', address: '456 Paper Lane, North', totalEmployees: 110),
    Branch(id: 'br_3', name: 'South wing', code: 'SW-03', address: '789 Gold Blvd, South', totalEmployees: 60),
    Branch(id: 'br_4', name: 'Science Block', code: 'SB-04', address: 'Science Campus A', totalEmployees: 70),
    Branch(id: 'br_5', name: 'Administrative Center', code: 'AC-05', address: 'Admin Wing B', totalEmployees: 30),
  ];

  static final List<Shift> shifts = [
    Shift(id: 'sh_1', name: 'General Shift', startTime: const TimeOfDay(hour: 9, minute: 0), endTime: const TimeOfDay(hour: 17, minute: 0), daysOfWeek: 'Mon - Fri'),
    Shift(id: 'sh_2', name: 'Morning Academic', startTime: const TimeOfDay(hour: 8, minute: 0), endTime: const TimeOfDay(hour: 14, minute: 0), daysOfWeek: 'Mon - Sat'),
    Shift(id: 'sh_3', name: 'Evening Lab', startTime: const TimeOfDay(hour: 14, minute: 0), endTime: const TimeOfDay(hour: 20, minute: 0), daysOfWeek: 'Mon - Fri'),
  ];

  static final List<Employee> employees = [
    Employee(
      id: 'emp_1',
      name: 'Alice Thompson',
      department: 'Mathematics',
      designation: 'Senior Lecturer',
      email: 'alice.t@karmsetu.com',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAGJ-Zpz8T1yD3F2KUHVSabWOfOQrfjAOdjk7lvz-UDZ4w7u7Cf5X7-ufEPLdn2_7FiD9Amg0RUm19N6bWXCPQnI9xQGEoqt3k9JsV04THIVF1HUXm7okLIDZ4bHYdKPG-gPwWT9Im715Uvpu74LsZdqS6X2sP_Ch4IMG6mnB_zW9DC5qHdCzJ8mN3Dn0ecKFsVhvWOn1W02ZFsrrjC5IM18WrdciCCX0wIooWmrG0HLniMfi7Nq9CI6TpYfcskhYI5T3V1VgeOEVc',
      baseSalary: 4500.00,
      rating: 4.9,
      status: 'Active',
      branchId: 'br_1',
      shiftId: 'sh_1',
    ),
    Employee(
      id: 'emp_2',
      name: 'David Chen',
      department: 'Administration',
      designation: 'Administrative Officer',
      email: 'david.c@karmsetu.com',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCIfIFFPWVLdCcNbkNwNJh2cVNuXkmE13gok8ifmc8PH8zA_yHSkP3ZRt137LnLYMrRDWdjxUAMweiHCsgAC-pSxM8LaVtuaeNVBozqAtcWMxgYn9z5STVliCo4L7Qctcp7Fi3OoimvCfetMCCENuPnc0BWkC_6HleydBI-hvUuMMC42Kx_uEB9xHLZZDXbCSEoM4BbtrBZg2hiH3-1ECMaS7vlYvMq0_1obcvqnrPZ6FGDDPLgR6ACQWn-4XQnLeqn6YL10goh8Zg',
      baseSalary: 3800.00,
      rating: 4.8,
      status: 'Active',
      branchId: 'br_5',
      shiftId: 'sh_1',
    ),
    Employee(
      id: 'emp_3',
      name: 'Elena Rodriguez',
      department: 'Literature',
      designation: 'Department Head',
      email: 'elena.r@karmsetu.com',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAxSvkLnRWvVAF7aXtBCIByxI1nd8546ndV6zucUjA3MQNRfqSq-mEioFe9n7dEDrLgiEoYwAhfsfF7V7JWUoj--eojBjnyxESqdKu_gGt7Yw8EH0lt-EJcyhxkxzaKXFIdQa8LGMnAfARGzDAUCmcHf4BPDiqsme9ct-WcQF5ImUWXh7Vno2eEB38_FNa2miXZ9KDEaI0gqpXVP8BDPjyFFy9ZQuR1GXXjb491VCrsRt63YD0BOHfTFz_gxpKQ_6d2Mukf3yI11aw',
      baseSalary: 5500.00,
      rating: 4.8,
      status: 'Active',
      branchId: 'br_1',
      shiftId: 'sh_2',
    ),
    Employee(
      id: 'emp_4',
      name: 'Julian Casablancas',
      department: 'Fine Arts',
      designation: 'Instructor',
      email: 'julian.c@karmsetu.com',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDJkqDVx3ts0YJhZhp83kG6a5l92pVgg6XyCXvAkvkA0VT-YYiAqp6kppG4bjOPqi7VB7fLoOZQAdlQoA_Os31JueL9o9gNjpflcjr30DTpSu72MuwW-Hze08jK8PjoJ6lp-rHtggoB8V19cMYCYjTs1oUDV5q-q_9MGsBXXgwyDeP4v1OtY0TbUbz9Fuyo5C9mIisOyRapnYKDe7mfK4TenJfJl-EQpSzY3sahGtBxEtn378XkPE8qr7HRIU9auvelvz7hfAI8qV4',
      baseSalary: 3200.00,
      rating: 4.6,
      status: 'Active',
      branchId: 'br_2',
      shiftId: 'sh_3',
    ),
    Employee(
      id: 'emp_5',
      name: 'Marcus Sterling',
      department: 'Science',
      designation: 'Research Assistant',
      email: 'marcus.s@karmsetu.com',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCsqUm_5MIRynJzSN34QbWJmy_8o1gLIq31bvZB0pujVKHYzQnbfbAEWzwK-8z4k3FBrp2-ioAEkcESmYQB6Jsw6A7R5OrSKhRaC203FwZz74kcDpBBjc6NRqhrf6xBK7DqP_hO_4gWZBHVHB2tHY90mDCsBEUZzyWuEA_NWGHKhUM-dmMCjpToMQ0jr7msmorzxuX6bcua_x_g4C7ivRzoIiDHQ-t4WvJMiAsl2tgitysoMmbaND7epjYO9HO80tQlKnawKMpVgdk',
      baseSalary: 2900.00,
      rating: 4.4,
      status: 'Active',
      branchId: 'br_4',
      shiftId: 'sh_2',
    ),
    Employee(
      id: 'emp_6',
      name: 'Sora Tanaka',
      department: 'Languages',
      designation: 'Lecturer',
      email: 'sora.t@karmsetu.com',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuB5V-LOsKY92Pndc_MSA36Xc4ABBVm2DG_jimjnEZcAx6Nm15EauVndfhSyNuSSUAvJJp_QOWF9TSndQzYNm7TM8J_xz_h9BsQDTuioKrHneyQaakEX8d1ruvQKjAS_7cP1qFTDQj111eH0qAOLYiTpkQLwLRDwTtWoiJplHnLJVVhnoyubGTg4WQO8H44_QoUB7Vijjp6PbLbLSZL8svdb26L3R9SQlGzvae--lXdMdaxwU024kmVtYYkBwlI0WiynwJuiLGsQZNQ',
      baseSalary: 4000.00,
      rating: 4.7,
      status: 'Disabled',
      branchId: 'br_3',
      shiftId: 'sh_1',
    ),
  ];

  static final List<AttendanceRecord> attendanceRecords = [
    AttendanceRecord(id: 'att_1', employeeId: 'emp_1', employeeName: 'Alice Thompson', department: 'Mathematics', date: DateTime.now(), clockIn: const TimeOfDay(hour: 8, minute: 55), clockOut: const TimeOfDay(hour: 17, minute: 5), status: 'Present'),
    AttendanceRecord(id: 'att_2', employeeId: 'emp_2', employeeName: 'David Chen', department: 'Administration', date: DateTime.now(), clockIn: const TimeOfDay(hour: 9, minute: 12), clockOut: const TimeOfDay(hour: 17, minute: 0), status: 'Late'),
    AttendanceRecord(id: 'att_3', employeeId: 'emp_3', employeeName: 'Elena Rodriguez', department: 'Literature', date: DateTime.now(), clockIn: const TimeOfDay(hour: 8, minute: 48), clockOut: const TimeOfDay(hour: 16, minute: 55), status: 'Present'),
    AttendanceRecord(id: 'att_4', employeeId: 'emp_4', employeeName: 'Julian Casablancas', department: 'Fine Arts', date: DateTime.now(), clockIn: null, clockOut: null, status: 'On Leave'),
    AttendanceRecord(id: 'att_5', employeeId: 'emp_5', employeeName: 'Marcus Sterling', department: 'Science', date: DateTime.now(), clockIn: null, clockOut: null, status: 'Absent'),
  ];

  static final List<LeaveRequest> leaveRequests = [
    LeaveRequest(
      id: 'lv_1',
      employeeId: 'emp_4',
      employeeName: 'Julian Brooks',
      designation: 'Senior Lecturer',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDJkqDVx3ts0YJhZhp83kG6a5l92pVgg6XyCXvAkvkA0VT-YYiAqp6kppG4bjOPqi7VB7fLoOZQAdlQoA_Os31JueL9o9gNjpflcjr30DTpSu72MuwW-Hze08jK8PjoJ6lp-rHtggoB8V19cMYCYjTs1oUDV5q-q_9MGsBXXgwyDeP4v1OtY0TbUbz9Fuyo5C9mIisOyRapnYKDe7mfK4TenJfJl-EQpSzY3sahGtBxEtn378XkPE8qr7HRIU9auvelvz7hfAI8qV4',
      leaveType: 'Sick Leave',
      startDate: DateTime.now().add(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 3)),
      days: 3,
      reason: 'Recovering from a severe seasonal flu. Doctor recommended bed rest for 72 hours.',
      status: 'Pending',
      remainingDays: 14,
    ),
    LeaveRequest(
      id: 'lv_2',
      employeeId: 'emp_6',
      employeeName: 'Sarah Jenkins',
      designation: 'Admin Head',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDIFIdG8a3kV0JHxk4UD95-UVSkAsmHRXHYgCMHUEqcluXi3U0mpxSnofrGCxX64ZY8lFkJM2niVAaqGVihfcAhWKR4MzE30Ls_tvadewAa53JBYCasGcviIZHs6X0mcDoFjyrKfjhF8vwCVAVnSCfBNspUBqVHnOoXcwSYrFmyi7BxpaORKJQ83IG8MBcPBjVrDWDhp8KVdqRO_895I3fU_uFHQUNn6x7gQXGwpf-Ov94MzPoQ5nqKC_BA9TBvY_6zVlEVENy9_NM',
      leaveType: 'Casual Leave',
      startDate: DateTime.now().add(const Duration(days: 5)),
      endDate: DateTime.now().add(const Duration(days: 8)),
      days: 4,
      reason: 'Family wedding event in another city. Will be available on email for urgent queries.',
      status: 'Pending',
      remainingDays: 8,
    ),
    LeaveRequest(
      id: 'lv_3',
      employeeId: 'emp_2',
      employeeName: 'David Chen',
      designation: 'Lab Technician',
      avatarUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCsqUm_5MIRynJzSN34QbWJmy_8o1gLIq31bvZB0pujVKHYzQnbfbAEWzwK-8z4k3FBrp2-ioAEkcESmYQB6Jsw6A7R5OrSKhRaC203FwZz74kcDpBBjc6NRqhrf6xBK7DqP_hO_4gWZBHVHB2tHY90mDCsBEUZzyWuEA_NWGHKhUM-dmMCjpToMQ0jr7msmorzxuX6bcua_x_g4C7ivRzoIiDHQ-t4WvJMiAsl2tgitysoMmbaND7epjYO9HO80tQlKnawKMpVgdk',
      leaveType: 'Unpaid',
      startDate: DateTime.now().add(const Duration(days: 10)),
      endDate: DateTime.now().add(const Duration(days: 15)),
      days: 6,
      reason: 'Personal travel for research and skill development workshop abroad.',
      status: 'Pending',
      remainingDays: 12,
    ),
  ];

  static final List<Holiday> holidays = [
    Holiday(id: 'hol_1', name: 'Summer Solstice Break', date: DateTime(2026, 6, 21), type: 'Academic'),
    Holiday(id: 'hol_2', name: 'Independence Day', date: DateTime(2026, 7, 4), type: 'National'),
    Holiday(id: 'hol_3', name: 'Labor Day', date: DateTime(2026, 9, 7), type: 'National'),
  ];

  static final List<Announcement> announcements = [
    Announcement(
      id: 'ann_1',
      title: 'Quarterly Staff Assessment',
      content: 'Please submit your department reports for Q2 by next Friday afternoon. Audits begin soon.',
      publishDate: DateTime.now().subtract(const Duration(hours: 4)),
      targetAudience: 'All Staff',
      status: 'Published',
    ),
    Announcement(
      id: 'ann_2',
      title: 'New Bio-Attendance Rule',
      content: 'Biometric fingerprint registers will close exactly 15 minutes after shift start starting Monday.',
      publishDate: DateTime.now().add(const Duration(days: 1)),
      targetAudience: 'All Staff',
      status: 'Scheduled',
    ),
  ];

  static final List<RecentActivity> recentActivities = [
    RecentActivity(id: 'act_1', title: 'New Employee Onboarded', description: 'Marcus Reed joined Science Dept.', timeAgo: '2 mins ago', icon: Icons.person_add),
    RecentActivity(id: 'act_2', title: 'Leave Approved', description: 'Sarah Jenkins (Admin) 3 days.', timeAgo: '45 mins ago', icon: Icons.approval),
    RecentActivity(id: 'act_3', title: 'Payroll Batch Generated', description: 'Oct 2023 Staff Disbursements.', timeAgo: '2 hours ago', icon: Icons.payments),
    RecentActivity(id: 'act_4', title: 'Late Attendance Flag', description: '12 employees marked late today.', timeAgo: '3 hours ago', icon: Icons.error_outline),
  ];

  // Global Settings Settings Rules
  static double overtimeRate = 1.5; // multiplier
  static double latePenalty = 15.00; // flat deduction
  static double leaveDeductionRate = 50.00; // flat deduction per unpaid leave day
}
