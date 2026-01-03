import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../utils/encryption_service.dart';
import '../utils/local_database_service.dart';
import '../../features/passwords/data/datasources/passwords_remote_datasource.dart';
import '../../features/passwords/data/repositories/passwords_repository_impl.dart';
import '../../features/passwords/domain/repositories/passwords_repository.dart';
import '../../features/passwords/cubit/passwords_list_cubit.dart';
import '../../features/audit/cubit/password_audit_cubit.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Core Services
  sl.registerLazySingleton(() => EncryptionService());
  sl.registerLazySingleton(() => LocalDatabaseService());

  // Network
  sl.registerLazySingleton(() => ApiClient());

  // ===== Passwords Feature =====
  // Data sources
  sl.registerLazySingleton<PasswordsLocalDataSource>(
    () => PasswordsLocalDataSourceImpl(),
  );

  // Repositories
  sl.registerLazySingleton<PasswordsRepository>(
    () => PasswordsRepositoryImpl(sl()),
  );

  // Cubits
  sl.registerFactory(
    () => PasswordsListCubit(
      repository: sl(),
      encryptionService: sl(),
    ),
  );

  // ===== Audit Feature =====
  sl.registerFactory(
    () => PasswordAuditCubit(
      repository: sl(),
      encryptionService: sl(),
    ),
  );
}
