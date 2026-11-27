import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/views/widget/web_create_category_screen_body.dart';

class CreateCategoryScreen extends StatelessWidget {
  const CreateCategoryScreen({super.key});
  static const String id = "WebCreateCategoryScreen";
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const WebCreateCategoryScreenBody(),
    );
  }
}
