import 'package:website_controller/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ExtendedInputWidget extends StatelessWidget {
  const ExtendedInputWidget({
    super.key,
    required this.controller,
    required this.label,
    this.required = true,
  });

  final TextEditingController controller;
  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      minLines: 1,
      maxLines: 6,

      controller: controller,
      validator: (value) {
        if (!required) return null;

        if (value == null || value.trim().isEmpty) {
          return S.of(context).thisFieldIsRequired;
        }

        return null;
      },
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
      ),
    );
  }
}
