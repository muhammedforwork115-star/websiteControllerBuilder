import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/services/google_analytics_services.dart';
import 'package:website_controller/core/services/service_locator.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/auth/presentation/view/widgets/sign_in_screen_body.dart';

class SigninScreen extends StatelessWidget {
  const SigninScreen({super.key});

  static const String routeName = 'SigninScreen';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GoogleAnalyticsCubit(getIt<GoogleAnalyticsService>()),
      child: const Scaffold(body: SigninScreenBody()),
    );
  }
}
