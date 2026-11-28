import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/kcolors.dart';

class CustomSidebarItem extends StatelessWidget {
  static const double _minimumWidthToShowTitle = 44;
  static const double _itemHeight = 46;

  final String title;
  final IconData icon;
  final bool isSelected;
  final bool isCollapsed;
  final VoidCallback onTap;

  const CustomSidebarItem({
    super.key,
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.isCollapsed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = (isSelected ? KColors.secondary : KColors.subtleMuted)
        .toColor();
    final textColor = (isSelected ? KColors.white : KColors.subtleMuted)
        .toColor();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Tooltip(
        message: isCollapsed ? title : '',
        child: Material(
          color: isSelected
              ? KColors.secondary.toColor().withValues(alpha: 0.15)
              : KColors.transparent.toColor(),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            hoverColor: KColors.white.toColor().withValues(alpha: 0.06),
            child: SizedBox(
              height: _itemHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showTitle =
                      !isCollapsed &&
                      constraints.maxWidth >= _minimumWidthToShowTitle;

                  return Padding(
                    padding: showTitle
                        ? const EdgeInsets.only(left: 5)
                        : const EdgeInsets.symmetric(horizontal: 5),
                    child: Row(
                      children: [
                        Icon(icon, size: 22, color: iconColor),

                        if (showTitle) const SizedBox(width: 14),

                        Expanded(
                          child: ClipRect(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              reverseDuration: const Duration(
                                milliseconds: 180,
                              ),
                              switchInCurve: Curves.easeIn,
                              switchOutCurve: Curves.easeOut,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              child: showTitle
                                  ? Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        title,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: textColor,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
