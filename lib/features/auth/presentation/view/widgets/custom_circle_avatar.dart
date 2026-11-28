import 'package:material_ui/material_ui.dart';

class CustomCircleAvatar extends StatelessWidget {
  const new({super.key, required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 37,
      backgroundColor: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.query_stats_rounded,
        size: 40,
        color: colorScheme.primary,
      ),
    );
  }
}
