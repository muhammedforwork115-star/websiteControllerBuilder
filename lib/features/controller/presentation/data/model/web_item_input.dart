import 'package:material_ui/material_ui.dart';

class WebItemInputModel {
  WebItemInputModel({
    required this.controller,
    required this.label,
    required this.key,
    this.isRequired = false,
  });

  final TextEditingController controller;
  final String label;
  final String key;
  final bool isRequired;
}
