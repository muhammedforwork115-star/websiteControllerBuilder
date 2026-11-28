import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/branch_names.dart';
import 'package:website_controller/core/cubits/main_nav_handler_cubit/main_nav_handler_cubit.dart';
import 'package:website_controller/features/controller/presentation/views/widget/products_item_screen_body_bloc.dart';

class ProductItemScreenBranch extends StatelessWidget {
  const ProductItemScreenBranch({super.key});
  static const String branchName = "ProductItemScreenBranch";

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainNavHandlerCubit, MainNavHandlerState>(
      builder: (context, state) {
        final category = state.selectedCategory;

        if (state.branchName != BranchNames.productItemScreenBranch ||
            category == null) {
          return const SizedBox.shrink();
        }

        return ProductsItemScreenBodyBloc(category: category);
      },
    );
  }
}
