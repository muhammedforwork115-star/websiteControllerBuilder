import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nested/nested.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/core/route_method.dart';
import 'package:website_controller/core/services/hive_services.dart';
import 'package:website_controller/core/services/service_locator.dart';
import 'package:website_controller/firebase_options.dart';
import 'package:website_controller/features/controller/data/services/supabase_services.dart';
import 'package:website_controller/features/controller/domain/repo/product_repo_imp.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SupabaseServices.supabaseIntial();
  await HiveServices.hiveInitial();
  configureDependencies();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    configureWindowsWindow();
  }
  runApp(const MyApp());
}

void configureWindowsWindow() {
  final window = WindowManager.instance.getCurrent();
  if (window == null) {
    throw StateError('The Windows application window is not available.');
  }

  window.title = 'Website Controller';
  window.minimumSize = const Size(800, 600).toNative();
  window.maximumSize = const Size(1600, 1000).toNative();
  window.setSize(const Size(1200, 800).toNative(), false);
  window.center();
  window.show();
  window.focus();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: blocProvidersMethod,
      child: MaterialApp(
        theme: .dark().copyWith(
          scaffoldBackgroundColor: const Color(KColors.mainBackground),
        ),
        themeMode: ThemeMode.dark,
        debugShowCheckedModeBanner: false,
        onGenerateRoute: onGenerateRoute,
      ),
    );
  }

  List<SingleChildWidget> get blocProvidersMethod {
    return [
      BlocProvider<WebsiteCategoryCubit>(
        create: (_) => WebsiteCategoryCubit(getIt<ProductRepoImp>()),
      ),
      BlocProvider<WebsiteProductCubit>(
        create: (_) => WebsiteProductCubit(getIt<ProductRepoImp>()),
      ),
    ];
  }
}
