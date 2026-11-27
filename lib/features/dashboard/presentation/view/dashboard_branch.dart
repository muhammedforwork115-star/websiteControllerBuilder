import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/dashboard/presentation/view/widgets/dashboard_screen_body_bloc.dart';

class DashboardScreen extends StatelessWidget {
  const new({super.key});
  static const String branchName = "DashboardBranch";
  @override
  Widget build(BuildContext context) {
    return const DashboardScreenBodyBloc();
  }
}
