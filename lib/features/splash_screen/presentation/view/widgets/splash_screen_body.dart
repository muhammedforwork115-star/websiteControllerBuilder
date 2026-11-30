import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:website_controller/core/assets.dart';
import 'package:website_controller/core/widgets/controller_scaffold_screen.dart';
import 'package:website_controller/features/auth/presentation/view/sign_in_screen.dart';
import 'package:website_controller/features/splash_screen/presentation/view_model/google_auth/google_auth_cubit.dart';
import 'package:website_controller/features/splash_screen/presentation/view_model/google_auth/google_auth_state.dart';

class SplashScreenBody extends StatefulWidget {
  const new({super.key});

  @override
  State<SplashScreenBody> createState() => _SplashScreenBodyState();
}

class _SplashScreenBodyState extends State<SplashScreenBody> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    final cubit = context.read<GoogleAuthCubit>();

    await cubit.autoSignIn().timeout(
      const Duration(seconds: 10),
      onTimeout: () => false,
    );

    if (!mounted) return;

    if (cubit.state is GoogleAuthAuthenticated) {
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        ControllerScaffoldScreen.routeName,
      );
    } else if (cubit.state is GoogleAuthUnauthenticated ||
        cubit.state is GoogleAuthError ||
        cubit.state is GoogleAuthLoading) {
      Navigator.pushReplacementNamed(context, SigninScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SizedBox(
          width: 200,
          child: Column(
            mainAxisAlignment: .center,
            crossAxisAlignment: .center,
            mainAxisSize: .min,
            children: [
              Lottie.asset(Assets.splashScreenAnimation),
              const SizedBox(height: 10),
              const Text("Loading"),
            ],
          ),
        ),
      ),
    );
  }
}
