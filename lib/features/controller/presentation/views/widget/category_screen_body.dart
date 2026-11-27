import 'package:website_controller/features/controller/presentation/views/widget/category_grid.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryScreenBody extends StatelessWidget {
  const CategoryScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WebsiteCategoryCubit, WebsiteCategoryState>(
      builder: (context, state) {
        if (state is WebsiteCategoryLoadState) {
          if (state.products.isEmpty) {
            return const Center(child: Text("No categories found yet"));
          }
          return WebsiteCategoryGrid(categories: state.products);
        } else if (state is WebsiteCategoryLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is WebsiteCategoryFailure) {
          return Center(child: Center(child: Text(state.failure.errMessage)));
        } else {
          return const Center(child: Text("no products in the website"));
        }
      },
    );
  }
}
