import 'package:get_it/get_it.dart';

// Services
import 'package:website_controller/core/services/google_analytics_services.dart';
import 'package:website_controller/features/auth/data/services/firestore_services.dart';
import 'package:website_controller/features/auth/data/services/google_auth_services.dart';
import 'package:website_controller/features/controller/presentation/data/services/image_compress.dart';
import 'package:website_controller/features/controller/presentation/data/services/img_picker.dart';
import 'package:website_controller/features/controller/presentation/data/services/supabase_services.dart';

// Repositories
import 'package:website_controller/features/auth/repo/auth_repo_imp.dart';
import 'package:website_controller/features/controller/domain/repo/product_repo_imp.dart';

// Cubits
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/splash_screen/presentation/view_model/google_auth/google_auth_cubit.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  _registerServices();
  _registerRepositories();
  _registerCubits();
}

// Services
void _registerServices() {
  getIt.registerLazySingleton(SupabaseServices.new);
  getIt.registerLazySingleton(ImagePickerServices.new);
  getIt.registerLazySingleton(ImageCompressionService.new);
  getIt.registerLazySingleton(GoogleAuthService.new);
  getIt.registerLazySingleton(FirestoreServices.new);

  getIt.registerLazySingleton(
    () => GoogleAnalyticsService(authService: getIt<GoogleAuthService>()),
  );
}

// Repositories
void _registerRepositories() {
  getIt.registerLazySingleton(
    () => ProductRepoImp(
      supabaseServices: getIt<SupabaseServices>(),
      imagePickerServices: getIt<ImagePickerServices>(),
      imageCompressionService: getIt<ImageCompressionService>(),
    ),
  );

  getIt.registerLazySingleton(
    () => AuthRepoImp(
      googleAuthService: getIt<GoogleAuthService>(),
      firestoreServices: getIt<FirestoreServices>(),
    ),
  );
}

// Cubits
void _registerCubits() {
  getIt.registerFactory(() => GoogleAuthCubit(getIt<AuthRepoImp>()));

  getIt.registerFactory(
    () => GoogleAnalyticsCubit(getIt<GoogleAnalyticsService>()),
  );
}
