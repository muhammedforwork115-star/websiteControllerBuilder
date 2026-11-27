import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';
import 'package:website_controller/features/controller/presentation/views/widget/product_items_grid.dart';

class ProductsItemScreenBodyBloc extends StatefulWidget {
  const new({super.key, required this.category});
  final WebCategoryModel category;
  @override
  State<ProductsItemScreenBodyBloc> createState() =>
      _ProductsItemScreenBodyBlocState();
}

class _ProductsItemScreenBodyBlocState
    extends State<ProductsItemScreenBodyBloc> {
  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  @override
  void didUpdateWidget(covariant ProductsItemScreenBodyBloc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category.categoryId != widget.category.categoryId) {
      _fetchProducts();
    }
  }

  void _fetchProducts() {
    context.read<WebsiteProductCubit>().fetchProducts(
      widget.category.categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WebsiteProductCubit, WebsiteProductState>(
      builder: (context, state) {
        if (state is WebsiteProductLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is WebsiteProductFailure) {
          return Center(child: Text(state.failure.errMessage));
        }

        if (state is WebsiteProductLoadState) {
          return ProductItemsGrid(products: state.products);
        }

        // Initial state — products not yet loaded
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
