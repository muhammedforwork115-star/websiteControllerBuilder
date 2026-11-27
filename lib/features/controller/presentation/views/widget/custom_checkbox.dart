import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/data/model/custom_check_box_model.dart';

class CustomCheckBox extends StatelessWidget {
  const CustomCheckBox({super.key, required this.customCheckBoxModel});
  final CustomCheckBoxModel customCheckBoxModel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: customCheckBoxModel.value,
          onChanged: (change) => customCheckBoxModel.onChanged(change ?? false),
        ),
        Text(customCheckBoxModel.label),
      ],
    );
  }
}
