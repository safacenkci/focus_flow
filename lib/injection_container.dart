import 'package:get_it/get_it.dart';
import 'core/services/audio_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/timer_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/theme_cubit.dart';
import 'features/premium/data/purchase_manager.dart';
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

  // --- Theme ---
  sl.registerFactory(() => ThemeCubit(sl()));

  // --- Features: Timer ---
  // Bloc
  sl.registerFactory(
    () => TimerBloc(
      storageService: sl(),
      purchaseManager: sl(),
      audioService: sl(),
      timerService: sl(),
      notificationService: sl(),
    ),
  );
}
