import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';
import 'package:website_controller/features/controller/presentation/views/widget/custom_styled_container.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/visitors_data_card.dart';

typedef AnalyticsItem = ({
  String title,
  IconData icon,
  int Function(GoogleAnalyticsLoaded) selector,
});

class VisitorsDataCards extends StatelessWidget {
  const VisitorsDataCards({super.key});

  static const items = <AnalyticsItem>[
    (
      title: 'Total Visitors',
      icon: Icons.people_outline,
      selector: _totalVisitors,
    ),
    (
      title: 'Realtime Visitors',
      icon: Icons.visibility_outlined,
      selector: _realtimeVisitors,
    ),
  ];

  static int _totalVisitors(GoogleAnalyticsLoaded state) => state.totalVisitors;

  static int _realtimeVisitors(GoogleAnalyticsLoaded state) =>
      state.realtimeVisitors;

  @override
  Widget build(BuildContext context) {
    return CustomStyledContainer(
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(items.length, (index) {
              final item = items[index];

              return BlocSelector<
                GoogleAnalyticsCubit,
                GoogleAnalyticsState,
                int?
              >(
                selector: (state) {
                  if (state is GoogleAnalyticsLoaded) {
                    return item.selector(state);
                  }
                  return null;
                },
                builder: (context, value) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 22),
                    child: VisitorsDataCard(title: item.title, value: value),
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }
}
