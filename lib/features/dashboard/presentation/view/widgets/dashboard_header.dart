import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/text_styles.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  Future<void> _refresh(BuildContext context) async {
    final cubit = context.read<GoogleAnalyticsCubit>();

    cubit.forceRefresh();

    await cubit.stream.firstWhere(
      (state) =>
          state is GoogleAnalyticsLoaded ||
          state is GoogleAnalyticsError ||
          state is GoogleAnalyticsCancelled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Website overview', style: TextStyles.extraBold25(context)),
              Text(
                'Live audience and visitor activity',
                style: TextStyles.regularSubtle(context),
              ),
            ],
          ),
        ),

        IconButton.filledTonal(
          onPressed: () async {
            await _refresh(context);
          },
          icon: const Icon(Icons.refresh_rounded),
          tooltip: 'Refresh analytics',
        ),
      ],
    );
  }
}
