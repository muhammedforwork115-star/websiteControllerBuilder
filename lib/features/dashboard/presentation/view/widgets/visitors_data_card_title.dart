import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/text_styles.dart';

class VisitorsDataCardsTitle extends StatelessWidget {
  const VisitorsDataCardsTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Text("Overview", style: TextStyles.bodySemiBold14(context));
  }
}
