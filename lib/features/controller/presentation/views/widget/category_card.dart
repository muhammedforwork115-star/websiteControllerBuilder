import 'package:cached_network_image/cached_network_image.dart';
import 'package:website_controller/core/assets.dart';
import 'package:website_controller/core/text_styles.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:material_ui/material_ui.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final WebCategoryModel product;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imgURl.trim();

    return IntrinsicHeight(
      child: Card(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .center,
              children: [
                Expanded(flex: 4, child: _Image(imageUrl: imageUrl)),
                const SizedBox(height: 14),
                Expanded(flex: 1, child: _Label(product: product)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const new({required this.product});

  final WebCategoryModel product;

  @override
  Widget build(BuildContext context) {
    return Text(
      product.categoryName,
      style: TextStyles.bodySemiBold14(context),
    );
  }
}

class _Image extends StatelessWidget {
  const new({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: CachedNetworkImage(
        width: 200,
        height: 200,
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
        errorWidget: (_, _, _) => Image.asset(
          Assets.noImage,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
