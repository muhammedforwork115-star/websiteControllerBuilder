import 'package:flutter/widgets.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this._imageUrl});

  final String _imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        _imageUrl,
        height: 120,
        width: 120,
        fit: BoxFit.cover,
      ),
    );
  }
}

class ProductImages extends StatelessWidget {
  const ProductImages({super.key, required this._imageUrls});

  final List<String> _imageUrls;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 120,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _imageUrls.length,
          separatorBuilder: (context, index) {
            return const SizedBox(width: 10);
          },
          itemBuilder: (context, index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                _imageUrls[index],
                height: 120,
                width: 120,
                fit: BoxFit.cover,
              ),
            );
          },
        ),
      ),
    );
  }
}
