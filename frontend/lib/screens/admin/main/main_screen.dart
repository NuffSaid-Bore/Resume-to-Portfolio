import 'package:SeeView/providers/menu_provider.dart';
import 'package:flutter/material.dart';
import 'package:SeeView/screens/admin/dashboard/dashboard_screen.dart';
import 'package:SeeView/screens/admin/main/components/side_menu.dart';
import 'package:SeeView/utils/responsive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuController = ref.watch(menuAppControllerProvider);
    return Scaffold(
      key: menuController.scaffoldKey,
      drawer: SideMenu(),
      onDrawerChanged: (isOpen) {
        ref.read(menuAppControllerProvider.notifier).setDrawerState(isOpen);
      },
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // We want this side menu only for large screen
            if (Responsive.isDesktop(context))
              Expanded(
                // default flex = 1
                // and it takes 1/6 part of the screen
                child: SideMenu(),
              ),
            Expanded(
              // It takes 5/6 part of the screen
              flex: 5,
              child: DashboardScreen(),
            ),
          ],
        ),
      ),
    );
  }
}
