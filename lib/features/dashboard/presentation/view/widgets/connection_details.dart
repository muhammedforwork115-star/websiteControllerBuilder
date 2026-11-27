import 'package:material_ui/material_ui.dart';

import 'detail_row.dart';

class ConnectionDetails extends StatelessWidget {
  const ConnectionDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        children: [
          const DetailRow(
            icon: Icons.analytics_outlined,
            label: 'Data source',
            value: 'Google Analytics',
          ),

          Divider(height: 1, indent: 58, color: colorScheme.outlineVariant),

          const DetailRow(
            icon: Icons.sync_rounded,
            label: 'Update frequency',
            value: 'Every 30 seconds',
          ),

          Divider(height: 1, indent: 58, color: colorScheme.outlineVariant),

          const DetailRow(
            icon: Icons.verified_outlined,
            label: 'Connection',
            value: 'Connected',
            success: true,
          ),
        ],
      ),
    );
  }
}
