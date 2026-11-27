import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/views/product_screen_details.dart';
import 'package:website_controller/features/controller/presentation/views/widget/custom_styled_container.dart';
import 'package:website_controller/features/controller/presentation/views/widget/product_card.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductItemsGrid extends StatelessWidget {
  const ProductItemsGrid({super.key, required this.products});

  final List<WebProductModel> products;

  @override
  Widget build(BuildContext context) {
    return CustomStyledContainer(
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: products.length,

        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 250,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemBuilder: (context, index) {
          final product = products[index];

          Future<void> deleteProduct() async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  title: const Text('حذف المنتج'),
                  content: const Text('هل أنت متأكد من حذف هذا المنتج؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('حذف'),
                    ),
                  ],
                );
              },
            );

            if (confirmed != true || !context.mounted) return;

            await context.read<WebsiteProductCubit>().deleteProduct(product.id);
          }

          return GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                WebProductScreenDetails.id,
                arguments: product,
              );
            },
            onLongPress: deleteProduct,
            child: ProductCard(product: product),
          );
        },
      ),
    );
  }
}
