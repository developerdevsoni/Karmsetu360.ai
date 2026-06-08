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
import '../features/attendance/presentation/bloc/attendance_bloc.dart' as _i186;
import '../features/employee/presentation/bloc/employee_bloc.dart' as _i863;
import '../features/task/data/repositories/task_repository.dart' as _i1041;
import '../features/task/presentation/bloc/task_bloc.dart' as _i768;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.factory<_i186.AttendanceBloc>(() => _i186.AttendanceBloc());
    gh.factory<_i863.EmployeeBloc>(() => _i863.EmployeeBloc());
    gh.lazySingleton<_i510.ApiClient>(() => _i510.ApiClient());
    gh.lazySingleton<_i1041.TaskRepository>(
      () => _i1041.TaskRepository(gh<_i510.ApiClient>()),
    );
    gh.factory<_i768.TaskBloc>(
      () => _i768.TaskBloc(gh<_i1041.TaskRepository>()),
    );
    return this;
  }
}
