import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/text_styles.dart';

class ErrorCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(
        child: Text(
          "there is an error, try again",
          textAlign: TextAlign.center,
          style: TextStyles.extraBold23Ink(context),
        ),
      ),
    );
  }
}
