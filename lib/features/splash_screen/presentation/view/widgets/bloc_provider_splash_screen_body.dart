import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/services/service_locator.dart';
import 'package:website_controller/features/auth/repo/auth_repo_imp.dart';
import 'package:website_controller/features/splash_screen/presentation/view/widgets/splash_screen_body.dart';
import 'package:website_controller/features/splash_screen/presentation/view_model/google_auth/google_auth_cubit.dart';

class BlocProviderSplashScreenBody extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GoogleAuthCubit(getIt<AuthRepoImp>()),
      child: const SplashScreenBody(),
    );
  }
}
