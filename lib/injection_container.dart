import 'package:get_it/get_it.dart';
import 'core/services/audio_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/timer_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/gamification_service.dart';
import 'core/services/sensor_service.dart';
import 'core/theme/theme_cubit.dart';
import 'features/premium/data/purchase_manager.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/timer/presentation/bloc/timer_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // --- Services ---
  final storageService = StorageService();
  await storageService.init();
  sl.registerSingleton<StorageService>(storageService);

  sl.registerLazySingleton<AudioService>(() => AudioService());

  final notificationService = NotificationService();
  await notificationService.init();
  sl.registerSingleton<NotificationService>(notificationService);

  sl.registerLazySingleton<TimerService>(() => TimerService(sl()));

  // --- Features: Premium ---
  sl.registerLazySingleton<PurchaseManager>(
    () => PurchaseManager(sl()),
  );

  // --- Phase 5: Advanced Features ---
  sl.registerLazySingleton<GamificationService>(
    () => GamificationService(sl(), sl()),
  );

  sl.registerLazySingleton<SensorService>(() => SensorService());

  // --- Theme ---
  sl.registerFactory(() => ThemeCubit(sl()));

  // --- Features: Settings ---
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl()),
  );

  sl.registerFactory(
    () => SettingsBloc(repository: sl()),
  );

  // --- Features: Timer ---
  // Bloc
  sl.registerFactory(
    () => TimerBloc(
      storageService: sl(),
      purchaseManager: sl(),
      audioService: sl(),
      timerService: sl(),
      notificationService: sl(),
      sensorService: sl(),
    ),
  );
}
