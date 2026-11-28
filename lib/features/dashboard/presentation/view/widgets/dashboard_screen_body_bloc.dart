import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/dashboard_loaded_content_with_force_refesh.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';

class DashboardScreenBodyBloc extends StatefulWidget {
  const new({super.key});

  @override
  State<DashboardScreenBodyBloc> createState() =>
      _DashboardScreenBodyBlocState();
}

class _DashboardScreenBodyBlocState extends State<DashboardScreenBodyBloc> {
  @override
  void initState() {
    super.initState();
    context.read<GoogleAnalyticsCubit>().startAnalytics();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GoogleAnalyticsCubit, GoogleAnalyticsState>(
      builder: (context, state) {
        return switch (state) {
          GoogleAnalyticsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          GoogleAnalyticsLoaded loaded =>
            DashboardLoadedContentWithForceRefresh(loaded: loaded),
          GoogleAnalyticsCancelled() => const Center(
            child: Text("operation have been canceled"),
          ),
          GoogleAnalyticsError error => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(textAlign: TextAlign.center, error.message),
            ),
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}
