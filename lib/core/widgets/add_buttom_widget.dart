import 'package:material_ui/material_ui.dart';
import 'package:website_controller/generated/l10n.dart';

class AddButtonWidget extends StatelessWidget {
  final Function onPressed;

  const AddButtonWidget({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: TextButton.icon(
        onPressed: () {
          onPressed();
        },

        label: Text(S.of(context).add),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
