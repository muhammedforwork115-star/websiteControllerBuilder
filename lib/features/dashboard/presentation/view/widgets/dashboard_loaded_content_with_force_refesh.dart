import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/dashboard_screen_loaded_content.dart';

class DashboardLoadedContentWithForceRefresh extends StatelessWidget {
  const new({super.key, required this.loaded});

  final GoogleAnalyticsLoaded loaded;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<GoogleAnalyticsCubit>().forceRefresh();
      },
      child: DashboardLoadedContent(state: loaded),
    );
  }
}
