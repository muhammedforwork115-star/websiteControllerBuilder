import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:website_controller/core/branch_names.dart';
import 'package:website_controller/core/cubits/main_nav_handler_cubit/main_nav_handler_cubit.dart';
import 'package:website_controller/core/services/google_analytics_services.dart';
import 'package:website_controller/core/services/service_locator.dart';
import 'package:website_controller/core/widgets/custom_sidebar.dart';
import 'package:website_controller/core/widgets/indexed_stack_bloc.dart';
import 'package:website_controller/core/widgets/nav_header.dart';
import 'package:website_controller/features/auth/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
import 'package:website_controller/features/controller/presentation/views/controller_branch.dart';
import 'package:website_controller/features/controller/presentation/views/products_item_branch.dart';
import 'package:website_controller/features/dashboard/presentation/view/dashboard_branch.dart';

class ControllerScaffoldScreen extends StatelessWidget {
  const ControllerScaffoldScreen({super.key});

  static const String routeName = 'ControllerScaffoldScreen';

  static const List<String> branchNames = [
    BranchNames.dashboardBranch,
    BranchNames.categoryBranch,
    BranchNames.productItemScreenBranch,
  ];

  static const List<Widget> branches = [
    DashboardScreen(),
    CategoryBranch(),
    ProductItemScreenBranch(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GoogleAnalyticsCubit(getIt<GoogleAnalyticsService>()),
        ),
        BlocProvider(create: (_) => MainNavHandlerCubit()),
      ],
      child: const Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomSidebar(),
            Expanded(
              child: AppContent(branchNames: branchNames, branches: branches),
            ),
          ],
        ),
      ),
    );
  }
}

class AppContent extends StatelessWidget {
  const AppContent({
    super.key,
    required this.branchNames,
    required this.branches,
  });

  final List<String> branchNames;
  final List<Widget> branches;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        navHeader(),
        Expanded(
          child: IndexedStackBloc(branchNames: branchNames, branches: branches),
        ),
      ],
    );
  }
}
// class AppContent extends StatelessWidget {
//   const new({super.key, required this.branchNames, required this.branches});

//   final List<String> branchNames;
//   final List<Widget> branches;

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         mainCustomAppbar(),
//         Expanded(
//           child: IndexedStackBloc(branchNames: branchNames, branches: branches),
//         ),
//       ],
//     );
//   }
// }
