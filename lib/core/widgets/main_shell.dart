import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import '../constants/app_colors.dart';
import 'erp_sidebar_drawer.dart';

final GlobalKey<ScaffoldState> mainShellScaffoldKey = GlobalKey<ScaffoldState>();

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final idx = navigationShell.currentIndex;

    return Scaffold(
      key: mainShellScaffoldKey,
      drawer: const ErpSidebarDrawer(),
      body: navigationShell,
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_main_pos',
        onPressed: () => context.push('/pos'),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        tooltip: 'Open Mobile POS',
        child: const Icon(Remix.bill_fill, size: 26),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: AppColors.surfacePrimary,
        surfaceTintColor: Colors.white,
        elevation: 8,
        notchMargin: 8,
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                label: 'Home',
                icon: idx == 0 ? Remix.home_5_fill : Remix.home_5_line,
                active: idx == 0,
                onTap: () => navigationShell.goBranch(0),
              ),
              _NavItem(
                label: 'Inventory',
                icon: idx == 1 ? Remix.store_2_fill : Remix.store_2_line,
                active: idx == 1,
                onTap: () => navigationShell.goBranch(1),
              ),
              const SizedBox(width: 44), // Space for center POS FAB
              _NavItem(
                label: 'Orders',
                icon: idx == 2 ? Remix.file_list_3_fill : Remix.file_list_3_line,
                active: idx == 2,
                onTap: () => navigationShell.goBranch(2),
              ),
              _NavItem(
                label: 'Reports',
                icon: idx == 3 ? Remix.bar_chart_box_fill : Remix.bar_chart_box_line,
                active: idx == 3,
                onTap: () => navigationShell.goBranch(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.brandSecondary : AppColors.secondaryText;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
