import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/cubits/main_nav_handler_cubit/main_nav_handler_cubit.dart';

class IndexedStackBloc extends StatelessWidget {
  const new({super.key, required this.branchNames, required this.branches});

  final List<String> branchNames;
  final List<Widget> branches;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MainNavHandlerCubit, MainNavHandlerState>(
      builder: (context, state) {
        final index = branchNames.indexOf(state.branchName);

        return IndexedStack(index: index == -1 ? 0 : index, children: branches);
      },
    );
  }
}
