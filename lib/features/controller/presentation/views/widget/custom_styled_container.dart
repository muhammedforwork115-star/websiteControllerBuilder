import 'package:flutter/widgets.dart';
import 'package:website_controller/core/helper_constants.dart';
import 'package:website_controller/core/kcolors.dart';

class CustomStyledContainer extends StatelessWidget {
  const new({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 20, bottom: 21),
      child: Container(
        padding: const .symmetric(vertical: 20, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(KColors.secondBackground),
          borderRadius: BorderRadius.circular(HelperConstants.borderRadius),
        ),
        child: child,
      ),
    );
  }
}
