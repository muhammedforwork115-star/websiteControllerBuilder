import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/visitors_data_card_title.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/visitors_data_cards.dart';

class VisitorsDataCardsAndTitle extends StatelessWidget {
  const VisitorsDataCardsAndTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [

        const Padding(
          padding: EdgeInsets.all(28.0),
          child: VisitorsDataCardsTitle(),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 28, right: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: double.infinity),
            child: const  VisitorsDataCards()
          ),
        ),
      ],
    );
  }
}
