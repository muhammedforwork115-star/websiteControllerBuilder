import 'package:website_controller/features/controller/domain/repo/product_repo_imp.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';

class WebsiteCategoryCubit extends Cubit<WebsiteCategoryState> {
  WebsiteCategoryCubit(this._productRepoImp) : super(WebsiteCategoryInitial());

  final ProductRepoImp _productRepoImp;

  int _fetchGeneration = 0;

  Future<void> fetchCategories() async {
    final generation = ++_fetchGeneration;
    emit(WebsiteCategoryLoading());

    final result = await _productRepoImp.fetchCategories();
    if (isClosed || generation != _fetchGeneration) return;

    result.fold(
      (failure) => emit(WebsiteCategoryFailure(failure: failure)),
      (categories) => emit(WebsiteCategoryLoadState(products: categories)),
    );
  }

  Future<void> insert(WebCategoryModel category) async {
    final result = await _productRepoImp.insertCategory(product: category);
    final shouldRefresh = result.fold((failure) {
      if (!isClosed) {
        emit(WebsiteCategoryFailure(failure: failure));
      }
      return false;
    }, (_) => true);
    if (shouldRefresh) await fetchCategories();
  }

  Future<void> deleteCategory(String categoryId) async {
    final result = await _productRepoImp.deleteCategoryAndProducts(categoryId);
    final shouldRefresh = result.fold((failure) {
      if (!isClosed) {
        emit(WebsiteCategoryFailure(failure: failure));
      }
      return false;
    }, (_) => true);
    if (shouldRefresh) await fetchCategories();
  }

  Future<void> uploadCategoryImage() async {
    emit(WebsiteCategoryLoading());

    final result = await _productRepoImp.uploadCategoryImage();

    result.fold(
      (failure) => emit(WebsiteCategoryFailure(failure: failure)),
      (imageUrl) => emit(WebsiteCategoryImageUploaded(imageUrl)),
    );
  }
}
