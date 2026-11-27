import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/core/screen_endpoints.dart';

abstract final class TextStyles {
  // Responsive Font Size
  static double _fontSize(
    BuildContext context, {
    required double base,
    required double mobile,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    return width < ScreenBreakpoints.mobile ? mobile : base;
  }

  // Theme
  static ThemeData _theme(BuildContext context) => Theme.of(context);

  static Color _textColor(BuildContext context) =>
      _theme(context).colorScheme.onSurface;

  static Color _mutedColor(BuildContext context) =>
      _theme(context).colorScheme.onSurfaceVariant;

  // Headings
  static TextStyle headlineBold(BuildContext context) => _theme(context)
      .textTheme
      .headlineSmall!
      .copyWith(
        fontSize: _fontSize(context, base: 24, mobile: 20),
        fontWeight: FontWeight.bold,
      );

  static TextStyle titleBold(BuildContext context) => _theme(context)
      .textTheme
      .titleLarge!
      .copyWith(
        fontSize: _fontSize(context, base: 22, mobile: 18),
        fontWeight: FontWeight.bold,
      );

  static TextStyle extraBold34(BuildContext context) =>
      _theme(context).textTheme.headlineMedium!.copyWith(
        fontSize: _fontSize(context, base: 34, mobile: 20),
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
      );

  static TextStyle extraBold30(BuildContext context) => _theme(context)
      .textTheme
      .headlineSmall!
      .copyWith(
        fontSize: _fontSize(context, base: 30, mobile: 18),
        fontWeight: FontWeight.w800,
      );

  static TextStyle regular30(BuildContext context) =>
      _theme(context).textTheme.headlineSmall!
          .copyWith(fontSize: _fontSize(context, base: 30, mobile: 18));

  static TextStyle extraBold25(BuildContext context) => _theme(context)
      .textTheme
      .headlineSmall!
      .copyWith(
        fontSize: _fontSize(context, base: 25, mobile: 16),
        fontWeight: FontWeight.w800,
      );

  static TextStyle extraBold23Ink(BuildContext context) =>
      _theme(context).textTheme.titleLarge!.copyWith(
        fontSize: _fontSize(context, base: 23, mobile: 16),
        fontWeight: FontWeight.w800,
        color: _textColor(context),
      );

  static TextStyle extraBold18(BuildContext context) => _theme(context)
      .textTheme
      .titleMedium!
      .copyWith(
        fontSize: _fontSize(context, base: 18, mobile: 14),
        fontWeight: FontWeight.w800,
      );

  static TextStyle bold18(BuildContext context) => _theme(context)
      .textTheme
      .titleMedium!
      .copyWith(
        fontSize: _fontSize(context, base: 18, mobile: 14),
        fontWeight: FontWeight.bold,
      );

  // Body
  static TextStyle bodyRelaxed(BuildContext context) =>
      _theme(context).textTheme.bodyLarge!
          .copyWith(height: 1.8, color: _mutedColor(context));

  static TextStyle bodyMediumMuted(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(color: _mutedColor(context));

  static TextStyle bodySemiBold14(BuildContext context) => _theme(context)
      .textTheme
      .bodyMedium!
      .copyWith(
        fontSize: _fontSize(context, base: 14, mobile: 12),
        fontWeight: FontWeight.w600,
      );

  static TextStyle regular18(BuildContext context) =>
      _theme(context).textTheme.bodyLarge!
          .copyWith(fontSize: _fontSize(context, base: 18, mobile: 14));

  static TextStyle regular14(BuildContext context) => _theme(context)
      .textTheme
      .bodyMedium!
      .copyWith(
        fontSize: _fontSize(context, base: 14, mobile: 12),
        color: _textColor(context),
      );

  static TextStyle regular24(BuildContext context) => _theme(context)
      .textTheme
      .bodyMedium!
      .copyWith(
        fontSize: _fontSize(context, base: 24, mobile: 16),
        color: _textColor(context),
      );
  static TextStyle regular12(BuildContext context) =>
      _theme(context).textTheme.bodySmall!
          .copyWith(fontSize: _fontSize(context, base: 12, mobile: 10));

  static TextStyle semiBold(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(fontWeight: FontWeight.w600);

  // Muted
  static TextStyle regularMuted(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(color: _mutedColor(context));

  static TextStyle regularSubtle(BuildContext context) =>
      _theme(context).textTheme.bodySmall!
          .copyWith(color: _mutedColor(context));

  static TextStyle semiBoldMuted(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(fontWeight: FontWeight.w600, color: _mutedColor(context));

  // Metrics
  static TextStyle metricLabel(BuildContext context) => semiBoldMuted(context);

  static TextStyle metricValue(BuildContext context) => extraBold34(context);

  static TextStyle metricDescription(BuildContext context) =>
      regular12(context);

  static TextStyle boldMuted(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(fontWeight: FontWeight.w700, color: _mutedColor(context));

  static TextStyle regularRelaxedMuted(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(height: 1.5, color: _mutedColor(context));

  // Contrast
  static TextStyle boldWhite(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(fontWeight: FontWeight.bold, color: _textColor(context));

  static TextStyle extraBold16White(BuildContext context) =>
      _theme(context).textTheme.titleMedium!.copyWith(
        fontSize: _fontSize(context, base: 16, mobile: 12),
        fontWeight: FontWeight.w800,
        color: _textColor(context),
      );

  static TextStyle regular13White70(BuildContext context) => _theme(context)
      .textTheme
      .bodySmall!
      .copyWith(
        fontSize: _fontSize(context, base: 13, mobile: 11),
        color: _mutedColor(context),
      );

  // Status
  static TextStyle regularStatusMessage(BuildContext context) =>
      _theme(context).textTheme.bodyMedium!
          .copyWith(color: _mutedColor(context));

  static TextStyle boldSuccess(BuildContext context) => _theme(context)
      .textTheme
      .bodyMedium!
      .copyWith(fontWeight: FontWeight.w700, color: KColors.success.toColor());

  static TextStyle extraBold10Success(BuildContext context) =>
      _theme(context).textTheme.bodySmall!.copyWith(
        fontSize: _fontSize(context, base: 10, mobile: 9),
        fontWeight: FontWeight.w800,
        color: KColors.success.toColor(),
      );
}
