import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/auth/presentation/view/widgets/analytics_loading.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';
import 'package:website_controller/features/auth/presentation/view/widgets/error_card.dart';
import 'package:website_controller/features/auth/presentation/view/widgets/sigin_card.dart';
import 'package:website_controller/core/widgets/controller_scaffold_screen.dart';

class SigninScreenBody extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GoogleAnalyticsCubit, GoogleAnalyticsState>(
      listener: (BuildContext context, GoogleAnalyticsState state) {
        if (state is GoogleAnalyticsLoaded) {
          Navigator.pushReplacementNamed(
            context,
            ControllerScaffoldScreen.routeName,
            arguments: state,
          );
        }
      },
      builder: (context, state) {
        if (state is GoogleAnalyticsLoading) {
          return const LoadingCard();
        } else if (state is GoogleAnalyticsError) {
          return ErrorCard(
            message: state.message,
            onRetry: () =>
                context.read<GoogleAnalyticsCubit>().startAnalytics(),
          );
        } else {
          return const SigninCard();
        }
      },
    );
  }
}
