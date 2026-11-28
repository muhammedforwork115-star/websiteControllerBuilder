import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';

class CustomIcon extends StatelessWidget {
  const CustomIcon({super.key, required this.icon});
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Icon(
      size: 18,
      icon,
      fontWeight: .w100,
      color: KColors.white70.toColor(),
    );
  }
}
