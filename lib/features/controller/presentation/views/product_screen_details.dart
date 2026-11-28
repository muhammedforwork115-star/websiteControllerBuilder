import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/views/update_image_screen.dart';
import 'package:website_controller/features/controller/presentation/views/widget/product_details.dart';

class WebProductScreenDetails extends StatefulWidget {
  const WebProductScreenDetails({super.key});
  static const String id = "WebProductScreenDetails";

  @override
  State<WebProductScreenDetails> createState() =>
      _WebProductScreenDetailsState();
}

class _WebProductScreenDetailsState extends State<WebProductScreenDetails> {
  late WebProductModel product;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    product = ModalRoute.of(context)!.settings.arguments as WebProductModel;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          ElevatedButton(
            onPressed: () async {
              // Receive the updated product back from UpdateScreen
              final updated = await Navigator.pushNamed(
                context,
                WebUpdateImageScreen.id,
                arguments: product,
              );
              if (updated is WebProductModel && mounted) {
                setState(() => product = updated);
              }
            },
            child: const Text("update image"),
          ),
        ],
        title: Text(product.productName),
      ),
      body: ProductDetails(webProductModel: product),
    );
  }
}
