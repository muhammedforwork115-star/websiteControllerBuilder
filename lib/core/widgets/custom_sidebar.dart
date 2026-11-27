import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/branch_names.dart';
import 'package:website_controller/core/cubits/main_nav_handler_cubit/main_nav_handler_cubit.dart';
import 'package:website_controller/core/kcolors.dart';
import 'package:website_controller/core/model/sidebar_item_model.dart';
import 'package:website_controller/core/widgets/custom_sidebar_item.dart';

class CustomSidebar extends StatefulWidget {
  const CustomSidebar({super.key});

  @override
  State<CustomSidebar> createState() => _CustomSidebarState();
}

class _CustomSidebarState extends State<CustomSidebar> {
  bool isCollapsed = false;
  int selectedIndex = 0;

  final List<SidebarItemModel> items = [
    const SidebarItemModel(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      branchName: BranchNames.dashboardBranch,
    ),
    const SidebarItemModel(
      title: 'Controller',
      icon: Icons.dashboard_outlined,
      branchName: BranchNames.categoryBranch,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: .infinity,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOutCubic,
          width: isCollapsed ? 60 : 250,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(
            color: Color(KColors.secondBackground),
            borderRadius: .all(.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 15),

              Row(
                children: [
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        isCollapsed = !isCollapsed;
                      });
                    },
                    icon: AnimatedRotation(
                      turns: isCollapsed ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              ...List.generate(items.length, (index) {
                final item = items[index];

                return CustomSidebarItem(
                  title: item.title,
                  icon: item.icon,
                  isSelected: selectedIndex == index,
                  isCollapsed: isCollapsed,
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                      context.read<MainNavHandlerCubit>().pageChanger(
                        item.branchName,
                      );
                    });
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
