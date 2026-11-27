import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/text_styles.dart';

class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.success = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          const SizedBox(width: 0),

          Icon(icon, color: colorScheme.onSurfaceVariant),

          const SizedBox(width: 15),

          Expanded(child: Text(label, style: TextStyles.semiBold(context))),

          Text(
            value,
            style: success
                ? TextStyles.boldSuccess(context)
                : TextStyles.boldMuted(context),
          ),
        ],
      ),
    );
  }
}
