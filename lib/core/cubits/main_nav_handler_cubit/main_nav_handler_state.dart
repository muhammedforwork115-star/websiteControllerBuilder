part of 'main_nav_handler_cubit.dart';

@immutable
sealed class MainNavHandlerState {
  const MainNavHandlerState();

  String get branchName;
  WebCategoryModel? get selectedCategory;
  List<BreadcrumbItem> get breadcrumbs;
}

final class MainNavBranchState extends MainNavHandlerState {
  @override
  final String branchName;

  @override
  final WebCategoryModel? selectedCategory;

  @override
  final List<BreadcrumbItem> breadcrumbs;

  const MainNavBranchState({
    required this.branchName,
    required this.breadcrumbs,
    this.selectedCategory,
  });
}
