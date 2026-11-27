import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';

class BreadcrumbItem {
  final String title;
  final String branchName;
  final WebCategoryModel? selectedCategory;

  const BreadcrumbItem({
    required this.title,
    required this.branchName,
    this.selectedCategory,
  });
}
