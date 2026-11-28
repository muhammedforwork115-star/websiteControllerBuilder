import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/visitors_data_card_title.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/visitors_data_cards.dart';

class VisitorsDataCardsAndTitle extends StatelessWidget {
  const VisitorsDataCardsAndTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: .start,
      children: [
        Padding(padding: EdgeInsets.all(28), child: VisitorsDataCardsTitle()),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: 28, right: 28),
            child: SizedBox(width: double.infinity, child: VisitorsDataCards()),
          ),
        ),
      ],
    );
  }
}
