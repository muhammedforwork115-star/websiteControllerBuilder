import 'package:website_controller/core/cubits/main_nav_handler_cubit/main_nav_handler_cubit.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/views/widget/custom_styled_container.dart';
import 'package:website_controller/features/controller/presentation/views/widget/delete_dialog_widget.dart';
import 'package:website_controller/features/controller/presentation/views/widget/category_card.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WebsiteCategoryGrid extends StatelessWidget {
  const WebsiteCategoryGrid({super.key, required this.categories});

  final List<WebCategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    return CustomStyledContainer(
      child: GridView.builder(
        padding: const EdgeInsets.all(30),
        itemCount: categories.length,
        physics: const .bouncing(),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 250,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),

        itemBuilder: (context, index) {
          final category = categories[index];

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: () {
              deleteCategoryMethod(context, category);
            },
            onTap: () {
              context.read<MainNavHandlerCubit>().openCategoryProducts(
                category,
              );
            },
            child: ProductCard(product: category),
          );
        },
      ),
    );
  }

  Future<dynamic> deleteCategoryMethod(
    BuildContext context,
    WebCategoryModel category,
  ) {
    return showDialog(
      context: context,
      builder: (dialogContext) => DeleteDialogWidget(
        id: category.categoryId,
        deleteFunction: () async {
          context.read<WebsiteCategoryCubit>().deleteCategory(
            category.categoryId,
          );
        },
      ),
    );
  }
}
