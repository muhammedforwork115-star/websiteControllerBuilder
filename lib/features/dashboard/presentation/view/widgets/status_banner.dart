import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/core/text_styles.dart';

class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.visitors});

  final int visitors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KColors.dashboardCardBackground.toColor(),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: KColors.statusBackground.toColor(),
            child: Icon(
              Icons.check_rounded,
              color: KColors.statusForeground.toColor(),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Analytics is connected',
                  style: TextStyles.extraBold16White(context),
                ),

                const SizedBox(height: 3),

                Text(
                  visitors == 0
                      ? 'Your website is being monitored.'
                      : '$visitors visitor${visitors == 1 ? '' : 's'} browsing right now.',
                  style: TextStyles.regularStatusMessage(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
