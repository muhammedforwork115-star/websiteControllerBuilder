import 'package:material_ui/material_ui.dart';

AppBar customAppbar({required String label}) {
  return AppBar(
    centerTitle: false,
    title: Padding(
      padding: const EdgeInsets.only(left: 20, top: 20),
      child: Text(label),
    ),
  );
}
