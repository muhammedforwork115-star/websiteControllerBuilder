import 'package:flutter/widgets.dart';

class S {
  const S();

  static S of(BuildContext context) => const S();

  String get add => 'Add';
  String get areYouSure => 'Are you sure';
  String get cancel => 'Cancel';
  String get customers => 'Customers';
  String get delete => 'Delete';
  String get navBarProducts => 'Products';
  String get navBarSell => 'Sell';
  String get prices => 'Prices';
  String get thisFieldIsRequired => 'This field is required';
}
