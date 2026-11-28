import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:website_controller/core/branch_names.dart';
import 'package:website_controller/core/model/bread_crump_item.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';

part 'main_nav_handler_state.dart';

class MainNavHandlerCubit extends Cubit<MainNavHandlerState> {
  MainNavHandlerCubit()
    : super(
        const MainNavBranchState(
          branchName: BranchNames.dashboardBranch,
          breadcrumbs: [
            BreadcrumbItem(
              title: 'Dashboard',
              branchName: BranchNames.dashboardBranch,
            ),
          ],
        ),
      );

  void pageChanger(String branchName) {
    if (state.branchName == branchName) return;

    emit(
      MainNavBranchState(
        branchName: branchName,
        breadcrumbs: _branchBreadcrumbs(branchName),
      ),
    );
  }

  void openCategoryProducts(WebCategoryModel category) {
    emit(
      MainNavBranchState(
        branchName: BranchNames.productItemScreenBranch,
        selectedCategory: category,
        breadcrumbs: [
          // const BreadcrumbItem(
          //   title: 'Controller',
          //   branchName: BranchNames.categoryBranch,
          // ),
          const BreadcrumbItem(
            title: 'Categories',
            branchName: BranchNames.categoryBranch,
          ),
          BreadcrumbItem(
            title: category.categoryName,
            branchName: BranchNames.productItemScreenBranch,
            selectedCategory: category,
          ),
        ],
      ),
    );
  }

  void navigateToBreadcrumb(int index) {
    final breadcrumbs = state.breadcrumbs;

    if (index < 0 || index >= breadcrumbs.length - 1) return;

    final target = breadcrumbs[index];

    emit(
      MainNavBranchState(
        branchName: target.branchName,
        selectedCategory: target.selectedCategory,
        breadcrumbs: breadcrumbs.sublist(0, index + 1),
      ),
    );
  }

  List<BreadcrumbItem> _branchBreadcrumbs(String branchName) {
    return switch (branchName) {
      BranchNames.dashboardBranch => const [
        BreadcrumbItem(
          title: 'Dashboard',
          branchName: BranchNames.dashboardBranch,
        ),
      ],
      // BranchNames.controllerBranch => const [
      //   BreadcrumbItem(
      //     title: 'Controller',
      //     branchName: BranchNames.categoryBranch,
      //   ),
      // ],
      BranchNames.categoryBranch => const [
        // BreadcrumbItem(
        //   title: 'Controller',
        //   branchName: BranchNames.controllerBranch,
        // ),
        BreadcrumbItem(
          title: 'Categories',
          branchName: BranchNames.categoryBranch,
        ),
      ],
      _ => [BreadcrumbItem(title: branchName, branchName: branchName)],
    };
  }
}
