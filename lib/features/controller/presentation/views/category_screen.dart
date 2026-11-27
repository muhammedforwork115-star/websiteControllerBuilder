import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';
import 'package:website_controller/features/controller/presentation/views/create_category_screen.dart';
import 'package:website_controller/features/controller/presentation/views/widget/category_screen_body.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  static const String id = "CategoryScreen";
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<WebsiteCategoryCubit>(context).fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const CategoryScreenBody(),
      floatingActionButton: _floatingActionButton(context),
    );
  }

  FloatingActionButton _floatingActionButton(BuildContext context) {
    return FloatingActionButton(
      child: const Icon(Icons.add),
      onPressed: () {
        Navigator.pushNamed(context, CreateCategoryScreen.id);
      },
    );
  }
}
