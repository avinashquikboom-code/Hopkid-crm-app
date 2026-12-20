import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/erp_modules.dart';
import '../../core/widgets/erp_sidebar_drawer.dart';
import '../authentication/auth_provider.dart';

class MoreModulesScreen extends ConsumerStatefulWidget {
  const MoreModulesScreen({super.key});

  @override
  ConsumerState<MoreModulesScreen> createState() => _MoreModulesScreenState();
}

class _MoreModulesScreenState extends ConsumerState<MoreModulesScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final q = _search.trim().toLowerCase();

    final visibleGroups = erpModuleGroups.where((g) => auth.hasPermission(g.moduleKey)).map((g) {
      if (q.isEmpty) return g;
      final matchedItems = g.items
          .where((i) => i.label.toLowerCase().contains(q) || g.title.toLowerCase().contains(q))
          .toList();
      return ErpModuleGroup(
        title: g.title,
        moduleKey: g.moduleKey,
        icon: g.icon,
        items: matchedItems,
      );
    }).where((g) => g.items.isNotEmpty).toList();

    return Scaffold(
      drawer: const ErpSidebarDrawer(),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('All ERP Modules'),
        actions: [
          IconButton(
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Remix.logout_box_r_line, color: AppColors.error),
            tooltip: 'Sign Out',
          ),
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Remix.menu_line),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
              tooltip: 'Open Sidebar',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search modules (e.g. Webhook, Loyalty, Purchase)...',
                prefixIcon: Icon(Remix.search_line),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: visibleGroups.length,
              itemBuilder: (ctx, idx) {
                final g = visibleGroups[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    initiallyExpanded: q.isNotEmpty || idx < 2,
                    leading: Icon(g.icon, color: AppColors.brandPrimary),
                    title: Text(
                      g.title,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    children: g.items
                        .map(
                          (item) => ListTile(
                            dense: true,
                            title: Text(
                              item.label,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            trailing: const Icon(Remix.arrow_right_s_line, size: 18),
                            onTap: () => context.push(item.route),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
