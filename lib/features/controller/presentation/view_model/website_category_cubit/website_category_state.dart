part of 'website_category_cubit.dart';

sealed class WebsiteCategoryState {}

final class WebsiteCategoryInitial extends WebsiteCategoryState {}

final class WebsiteCategoryLoading extends WebsiteCategoryState {}

final class WebsiteCategoryFailure extends WebsiteCategoryState {
  final Failure failure;

  WebsiteCategoryFailure({required this.failure});
}

final class WebsiteCategoryLoadState extends WebsiteCategoryState {
  List<WebCategoryModel> products;

  WebsiteCategoryLoadState({required this.products});
}

final class WebsiteCategoryImageUploaded extends WebsiteCategoryState {
  final String imagePath;

  WebsiteCategoryImageUploaded(this.imagePath);
}
