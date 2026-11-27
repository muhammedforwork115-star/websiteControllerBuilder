import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/custom_icon.dart';

class CustomSearchBar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 39,
      child: TextField(
        cursorWidth: 3.0,
        cursorHeight: 22.0,
        cursorRadius: const Radius.circular(5),
        cursorColor: KColors.subtleMuted.toColor(),
        decoration: inputDecoration(),
      ),
    );
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      prefixIcon: const CustomIcon(icon: Icons.search_outlined),
      enabledBorder: borederStyle(),
      errorBorder: borederStyle(),
      focusedBorder: borederStyle(),
      disabledBorder: borederStyle(),
      filled: true,
      fillColor: KColors.dashboardSurfaceSec.toColor(),
      hintStyle: hintStyle(),
      contentPadding: const EdgeInsets.only(bottom: 18, left: 8),
      hintText: 'Search',
      border: InputBorder.none,
    );
  }

  TextStyle hintStyle() => const TextStyle(fontSize: 14, color: Colors.grey);

  OutlineInputBorder borederStyle() {
    return const OutlineInputBorder(
      borderSide: .none,
      borderRadius: .all(.circular(20)),
    );
  }
}
