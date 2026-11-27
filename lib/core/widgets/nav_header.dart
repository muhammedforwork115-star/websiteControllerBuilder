import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/cubits/main_nav_handler_cubit/main_nav_handler_cubit.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/features/controller/presentation/views/widget/custom_styled_container.dart';

Padding navHeader() => Padding(
  padding: const EdgeInsets.only(top: 24),

  child: CustomStyledContainer(
    child: AppBar(
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      backgroundColor: const Color(KColors.transparent),
      toolbarHeight: 25,
      centerTitle: false,
      title: BlocBuilder<MainNavHandlerCubit, MainNavHandlerState>(
        builder: (context, state) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(state.breadcrumbs.length, (index) {
                final isLast = index == state.breadcrumbs.length - 1;
                final breadcrumb = state.breadcrumbs[index];

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (index > 0) const Icon(Icons.chevron_right, size: 18),

                    TextButton(
                      onPressed: isLast
                          ? null
                          : () => context
                                .read<MainNavHandlerCubit>()
                                .navigateToBreadcrumb(index),
                      child: Text(
                        breadcrumb.title,
                        style: TextStyle(
                          fontWeight: isLast
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          );
        },
      ),
    ),
  ),
);
