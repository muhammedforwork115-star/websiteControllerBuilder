import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/core/text_styles.dart';

class VisitorsDataCard extends StatelessWidget {
  const VisitorsDataCard({super.key, required this.title, required this.value});

  final String title;
  final int? value;

  @override
  Widget build(BuildContext context) {
    return Container(
      
      width: 200,
      decoration: BoxDecoration(
        color: KColors.mainBackground.toColor(),
        borderRadius: .circular(20),
      ),
      padding: const .symmetric(horizontal:20, vertical: 20),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .start,
        children: [
          Text(title, style: TextStyles.regular14(context)),
          const Spacer(),
          Text(value?.toString() ?? '--', style: TextStyles.regular24(context)),
        ],
      ),
    );
  }
}
