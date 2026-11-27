import 'dart:async';

import 'package:dartz/dartz.dart';
 import 'package:website_controller/core/failure/failure.dart';
import 'package:website_controller/features/controller/domain/repo/product_repo_imp.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_category_cubit/website_category_cubit.dart';

 
class WebsiteCategoryCubit extends Cubit<WebsiteCategoryState> {
  WebsiteCategoryCubit(this._productRepoImp) : super(WebsiteCategoryInitial());

  final ProductRepoImp _productRepoImp;

  StreamSubscription<Either<Failure, List<WebCategoryModel>>>? _subscription;

  /// Call this once (e.g. in initState)
  void fetchCategories() {
    emit(WebsiteCategoryLoading());

    _subscription?.cancel();

    _subscription = _productRepoImp.fetchCategories().listen((result) {
      result.fold(
        (failure) {
          emit(WebsiteCategoryFailure(failure: failure));
        },
        (categories) {
          emit(WebsiteCategoryLoadState(products: categories));
        },
      );
    });
  }

  Future<void> insert(WebCategoryModel category) async {
    final result = await _productRepoImp.insertCategory(product: category);

    result.fold((failure) => emit(WebsiteCategoryFailure(failure: failure)), (
      _,
    ) {
      // Do nothing.
      // Supabase Stream will emit the updated list automatically.
    });
  }

  Future<void> deleteCategory(String categoryId) async {
    final result = await _productRepoImp.deleteCategoryAndProducts(categoryId);

    result.fold((failure) => emit(WebsiteCategoryFailure(failure: failure)), (
      _,
    ) {
      // Do nothing.
      // Supabase Stream will emit the updated list automatically.
    });
  }

  Future<void> uploadCategoryImage() async {
    emit(WebsiteCategoryLoading());

    final result = await _productRepoImp.uploadCategoryImage();

    result.fold(
      (failure) => emit(WebsiteCategoryFailure(failure: failure)),
      (imageUrl) => emit(WebsiteCategoryImageUploaded(imageUrl)),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
