import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import '../../features/authentication/auth_provider.dart';
import '../constants/app_colors.dart';
import '../constants/erp_modules.dart';

class ErpSidebarDrawer extends ConsumerStatefulWidget {
  const ErpSidebarDrawer({super.key});

  @override
  ConsumerState<ErpSidebarDrawer> createState() => _ErpSidebarDrawerState();
}

class _ErpSidebarDrawerState extends ConsumerState<ErpSidebarDrawer> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final currentUri = GoRouterState.of(context).uri.toString();
    final q = _search.trim().toLowerCase();

    final groups = erpModuleGroups.where((g) => auth.hasPermission(g.moduleKey)).map((g) {
      if (q.isEmpty) return g;
      final matched = g.items
          .where((i) => i.label.toLowerCase().contains(q) || g.title.toLowerCase().contains(q))
          .toList();
      return ErpModuleGroup(
        title: g.title,
        moduleKey: g.moduleKey,
        icon: g.icon,
        items: matched,
      );
    }).where((g) => g.items.isNotEmpty).toList();

    return Drawer(
      width: 300,
      backgroundColor: AppColors.brandSecondary,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.brandPrimary, AppColors.brandSecondary],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Column(
            children: [
              // Brand & User Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.asset(
                            'assets/images/hopkid_logo.png',
                            height: 26,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${auth.userName} · ${auth.roleName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Remix.close_line, color: Colors.white70, size: 20),
                          tooltip: 'Close',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Search Bar
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                      cursorColor: AppColors.brandAccent,
                      decoration: InputDecoration(
                        hintText: 'Search modules...',
                        hintStyle: const TextStyle(color: Colors.white60, fontSize: 12.5),
                        prefixIcon: const Icon(Remix.search_line, color: Colors.white70, size: 18),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.14),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.brandAccent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Quick Top Shortcuts
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickPill(
                        label: 'Dashboard',
                        icon: Remix.dashboard_line,
                        active: currentUri == '/home',
                        onTap: () {
                          Navigator.pop(context);
                          context.go('/home');
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickPill(
                        label: 'POS Billing',
                        icon: Remix.computer_line,
                        active: currentUri == '/pos',
                        accent: true,
                        onTap: () {
                          Navigator.pop(context);
                          context.push('/pos');
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.15)),

              // Expandable ERP Module Groups
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  itemCount: groups.length,
                  itemBuilder: (_, idx) {
                    final g = groups[idx];
                    final hasActiveChild = g.items.any((i) => currentUri == i.route);
                    return Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                        iconTheme: const IconThemeData(color: Colors.white70),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Material(
                          color: hasActiveChild
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: ExpansionTile(
                          initiallyExpanded: q.isNotEmpty || hasActiveChild,
                          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                          iconColor: AppColors.brandAccent,
                          collapsedIconColor: Colors.white70,
                          leading: Icon(g.icon, size: 19, color: Colors.white),
                          title: Text(
                            g.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: Colors.white,
                            ),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 10, 8),
                          children: g.items.map((item) {
                            final active = currentUri == item.route;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                  context.push(item.route);
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: active ? Colors.white : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.label,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                            color: active ? AppColors.brandSecondary : Colors.white,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Remix.arrow_right_s_line,
                                        size: 16,
                                        color: active ? AppColors.brandSecondary : Colors.white60,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Footer Sign Out
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.16))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Hopkid ERP v2.0',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) context.go('/login');
                      },
                      icon: const Icon(Remix.logout_box_r_line, size: 16, color: AppColors.brandAccent),
                      label: const Text(
                        'Sign Out',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.accent = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final bg = active
        ? Colors.white
        : accent
            ? AppColors.brandAccent
            : Colors.white.withValues(alpha: 0.15);
    final fg = active || accent ? AppColors.primaryText : Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
