import 'package:get_it/get_it.dart';

import '../core/api/api_client.dart';
import '../core/storage/local_storage_service.dart';
import '../core/storage/secure_storage_service.dart';
import '../features/auth/data/datasource/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/send_otp_usecase.dart';
import '../features/auth/domain/usecases/verify_otp_usecase.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl.registerLazySingleton(() => SecureStorageService());

  sl.registerLazySingleton(() => LocalStorageService());

  sl.registerLazySingleton(() => ApiClient());

  sl.registerLazySingleton(() => AuthRemoteDatasource());

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthRemoteDatasource>()),
  );

  sl.registerLazySingleton(() => SendOtpUsecase(sl<AuthRepository>()));

  sl.registerLazySingleton(() => VerifyOtpUsecase(sl<AuthRepository>()));

  sl.registerFactory(
    () => AuthBloc(sl<SendOtpUsecase>(), sl<VerifyOtpUsecase>()),
  );
}
