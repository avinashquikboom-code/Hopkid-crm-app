import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/erp_sidebar_drawer.dart';
import '../authentication/auth_provider.dart';
import 'dashboard_charts.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _kpis = [];
  List<Map<String, dynamic>> _recentInvoices = [];
  List<Map<String, dynamic>> _salesTrend = [];
  List<Map<String, dynamic>> _paymentBreakdown = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = ref.read(authProvider);
      final res = await ref
          .read(authProvider.notifier)
          .repo
          .getDashboardSummary(
            financialYear: auth.financialYear,
            branchId: auth.activeBranchId,
          );
      if (!mounted) return;
      setState(() {
        _kpis = List<Map<String, dynamic>>.from(res['kpis'] ?? []);
        _recentInvoices = List<Map<String, dynamic>>.from(
          res['recentInvoices'] ?? [],
        );
        _salesTrend = List<Map<String, dynamic>>.from(res['salesTrend'] ?? []);
        _paymentBreakdown = List<Map<String, dynamic>>.from(
          res['paymentBreakdown'] ?? [],
        );
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to connect to Hopkid server. Check connection and pull to retry.';
        _loading = false;
      });
    }
  }

  String _formatKpi(Map<String, dynamic> kpi) {
    final val = (kpi['value'] as num?) ?? 0;
    final fmt = kpi['format']?.toString() ?? 'number';
    if (fmt == 'currency') return Formatters.currency(val);
    if (fmt == 'percent') return Formatters.percent(val);
    return Formatters.number(val);
  }

  String _mapRoute(String webRoute) {
    if (webRoute.contains('invoices')) return '/sales/invoices';
    if (webRoute.contains('customers')) return '/contacts/customers';
    if (webRoute.contains('suppliers')) return '/contacts/suppliers';
    if (webRoute.contains('purchase/returns')) return '/purchase/returns';
    if (webRoute.contains('purchase')) return '/purchase/list';
    if (webRoute.contains('expenses')) return '/payments/expenses';
    if (webRoute.contains('payment-received'))
      return '/payments/PAYMENT_RECEIVED';
    if (webRoute.contains('take-money-out')) return '/payments/TAKE_MONEY_OUT';
    if (webRoute.contains('products')) return '/inventory/products';
    if (webRoute.contains('sales-register')) return '/pos/registers';
    if (webRoute.contains('exchanges')) return '/pos/exchanges';
    if (webRoute.contains('banks')) return '/crud/banks';
    if (webRoute.contains('ecommerce')) return '/ecommerce/orders';
    if (webRoute.contains('reports')) return '/reports';
    return '/more';
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 900
        ? 4
        : width >= 600
        ? 3
        : 2;

    const pastelColors = [
      AppColors.mintPastel,
      AppColors.peachPastel,
      AppColors.lemonPastel,
      AppColors.lavenderPastel,
    ];

    return Scaffold(
      drawer: const ErpSidebarDrawer(),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.mintPastel,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Remix.vip_crown_2_fill,
                color: AppColors.brandPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hopkid',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${auth.userName} · ${auth.roleName}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Remix.refresh_line),
            tooltip: 'Refresh',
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
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.brandPrimary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Financial Year & Warehouse Filter Bar
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: auth.financialYear,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Financial Year',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: '2026-2027',
                        child: Text('FY 2026-2027'),
                      ),
                      DropdownMenuItem(
                        value: '2025-2026',
                        child: Text('FY 2025-2026'),
                      ),
                      DropdownMenuItem(
                        value: '2024-2025',
                        child: Text('FY 2024-2025'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(authProvider.notifier).setFinancialYear(v);
                        _load();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    initialValue: auth.activeBranchId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Warehouse / Branch',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Branches'),
                      ),
                      ...auth.branches.map(
                        (b) => DropdownMenuItem<int?>(
                          value: b['id'] as int?,
                          child: Text(
                            b['name']?.toString() ?? '',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      ref.read(authProvider.notifier).setActiveBranch(v);
                      _load();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_error != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Icon(
                        Remix.error_warning_line,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                ),
              )
            else if (_loading)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.65,
                ),
                itemCount: 8,
                itemBuilder: (_, _) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                ),
              )
            else ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                ),
                itemCount: _kpis.length,
                itemBuilder: (ctx, idx) {
                  final kpi = _kpis[idx];
                  final bg = pastelColors[idx % pastelColors.length];
                  return InkWell(
                    onTap: () =>
                        context.push(_mapRoute(kpi['route']?.toString() ?? '')),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: AppColors.surfacePrimary,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              kpi['label']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.brandSecondary,
                              ),
                            ),
                          ),
                          Text(
                            _formatKpi(kpi),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              DashboardChartsSection(
                salesTrend: _salesTrend,
                paymentBreakdown: _paymentBreakdown,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Invoices',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: () => context.push('/sales/invoices'),
                    child: const Text('View All'),
                  ),
                ],
              ),
              if (_recentInvoices.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No recent invoices found.')),
                  ),
                )
              else
                ..._recentInvoices.map(
                  (inv) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        inv['invoice_no']?.toString() ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandSecondary,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${inv['customer_name'] ?? 'Walk-in'} · ${inv['invoice_date'] ?? ''} · ${inv['payment_mode'] ?? ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        Formatters.currency(inv['total_amount'] as num?),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () => context.push('/sales/invoices'),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
