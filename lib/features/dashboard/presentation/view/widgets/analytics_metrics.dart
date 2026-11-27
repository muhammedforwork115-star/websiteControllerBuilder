import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';

import 'metric_card.dart';

class AnalyticsMetrics extends StatelessWidget {
  const AnalyticsMetrics({
    super.key,
    required this.totalVisitors,
    required this.realtimeVisitors,
    required this.isCompact,
  });

  final int totalVisitors;
  final int realtimeVisitors;
  final bool isCompact;

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        MetricCard(
          width: isCompact ? width - 40 : 300,
          icon: Icons.group_outlined,
          iconBackground: KColors.dashboardSurfaceSec.toColor(),
          iconColor: KColors.secondary.toColor(),
          label: 'Unique visitors',
          value: _formatNumber(totalVisitors),
          description: 'Unique visitors of this week',
        ),

        MetricCard(
          width: isCompact ? width - 40 : 300,
          icon: Icons.wifi_tethering_rounded,
          iconBackground: KColors.dashboardSurfaceSec.toColor(),
          iconColor: KColors.success.toColor(),
          label: 'Visitors online now',
          value: _formatNumber(realtimeVisitors),
          description: 'Active in the last 30 minutes',
          live: true,
        ),
      ],
    );
  }
}
