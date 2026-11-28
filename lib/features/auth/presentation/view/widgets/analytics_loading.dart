import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/text_styles.dart';

class LoadingCard extends StatelessWidget {
  const LoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 18),
          Text(
            'Connecting to analytics…',
            style: TextStyles.regularMuted(context),
          ),
        ],
      ),
    );
  }
}
