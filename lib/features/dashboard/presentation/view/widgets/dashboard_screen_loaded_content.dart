import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';
import 'package:website_controller/core/widgets/visitors_data_cards_and_title.dart';

class DashboardLoadedContent extends StatelessWidget {
  const new({super.key, required this.state});

  final GoogleAnalyticsLoaded state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: const IntrinsicHeight(child: VisitorsDataCardsAndTitle()),
        ),
      ),
    );
  }
}
