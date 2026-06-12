// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../core/network/api_client.dart' as _i510;
import '../features/attendance/data/repositories/attendance_repository.dart'
    as _i192;
import '../features/attendance/presentation/bloc/attendance_bloc.dart' as _i186;
import '../features/employee/data/repositories/employee_repository.dart'
    as _i231;
import '../features/employee/presentation/bloc/employee_bloc.dart' as _i863;
import '../features/leave/data/repositories/leave_repository.dart' as _i36;
import '../features/task/data/repositories/task_repository.dart' as _i1041;
import '../features/task/presentation/bloc/task_bloc.dart' as _i768;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i510.ApiClient>(() => _i510.ApiClient());
    gh.lazySingleton<_i192.AttendanceRepository>(
      () => _i192.AttendanceRepository(gh<_i510.ApiClient>()),
    );
    gh.lazySingleton<_i231.EmployeeRepository>(
      () => _i231.EmployeeRepository(gh<_i510.ApiClient>()),
    );
    gh.lazySingleton<_i36.LeaveRepository>(
      () => _i36.LeaveRepository(gh<_i510.ApiClient>()),
    );
    gh.lazySingleton<_i1041.TaskRepository>(
      () => _i1041.TaskRepository(gh<_i510.ApiClient>()),
    );
    gh.factory<_i768.TaskBloc>(
      () => _i768.TaskBloc(gh<_i1041.TaskRepository>()),
    );
    gh.factory<_i186.AttendanceBloc>(
      () => _i186.AttendanceBloc(gh<_i192.AttendanceRepository>()),
    );
    gh.factory<_i863.EmployeeBloc>(
      () => _i863.EmployeeBloc(gh<_i231.EmployeeRepository>()),
    );
    return this;
  }
}
