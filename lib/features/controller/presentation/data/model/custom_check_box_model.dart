import 'package:flutter/foundation.dart';

class CustomCheckBoxModel {
  CustomCheckBoxModel({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  bool value;
  final ValueChanged<bool> onChanged;
}
