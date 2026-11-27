import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/views/widget/web_create_item_screen_body.dart';

class WebCreateItemScreen extends StatelessWidget {
  const WebCreateItemScreen({super.key});
  static const String id = "WebCreateItemScreen";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("create products")),
      body: const WebCreateItemScreenBody(),
    );
  }
}
