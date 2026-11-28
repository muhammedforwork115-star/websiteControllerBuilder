import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/text_styles.dart';

import 'live_badge.dart';

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.width,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.description,
    this.live = false,
  });

  final double width;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String label;
  final String value;
  final String description;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: width,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const Spacer(),
              if (live) const LiveBadge(),
            ],
          ),

          const SizedBox(height: 25),

          Text(label, style: TextStyles.metricLabel(context)),

          const SizedBox(height: 4),

          Text(value, style: TextStyles.metricValue(context)),

          const SizedBox(height: 7),

          Text(description, style: TextStyles.metricDescription(context)),
        ],
      ),
    );
  }
}
