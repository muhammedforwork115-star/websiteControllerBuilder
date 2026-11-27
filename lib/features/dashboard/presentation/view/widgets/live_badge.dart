import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/core/text_styles.dart';

class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: KColors.success.toColor()),
          const SizedBox(width: 5),
          Text('LIVE', style: TextStyles.extraBold10Success(context)),
        ],
      ),
    );
  }
}
