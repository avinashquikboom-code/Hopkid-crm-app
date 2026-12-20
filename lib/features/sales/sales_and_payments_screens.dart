import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/erp_sidebar_drawer.dart';
import '../authentication/auth_provider.dart';

class InvoicesScreen extends ConsumerStatefulWidget {
  const InvoicesScreen({super.key, this.title = 'Sales Invoices'});

  final String title;

  @override
  ConsumerState<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends ConsumerState<InvoicesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/invoices', search: _search, pageSize: 50);
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showDetails(int id) async {
    final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/invoices/$id');
    if (!mounted) return;
    final inv = Map<String, dynamic>.from(res['item'] as Map);
    final lines = List<Map<String, dynamic>>.from(res['items'] ?? []);
    final due = (inv['due_amount'] as num?)?.toDouble() ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(inv['invoice_no']?.toString() ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${inv['customer_name']} · ${inv['invoice_date']} · ${inv['payment_mode']}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
            const Divider(height: 20),
            ...lines.map((l) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('${l['product_name']} x ${l['qty']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
                      Text(Formatters.currency(l['net_amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                )),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: ${Formatters.currency(inv['total_amount'] as num?)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                if (due > 0)
                  ElevatedButton(
                    onPressed: () async {
                      await ref.read(authProvider.notifier).repo.postAction(
                        '/invoices/$id/receive-payment',
                        {'amount': due, 'payment_mode': 'CASH'},
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      _load();
                    },
                    child: Text('Collect Due (${Formatters.currency(due)})'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const ErpSidebarDrawer(),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(widget.title),
        actions: [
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
              onChanged: (v) {
                _search = v;
                _load();
              },
              decoration: const InputDecoration(
                hintText: 'Search invoice no or customer...',
                prefixIcon: Icon(Remix.search_line),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? const Center(child: Text('No invoices found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: _items.length,
                          itemBuilder: (_, idx) {
                            final inv = _items[idx];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                onTap: () => _showDetails(inv['id'] as int),
                                title: Text(inv['invoice_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                                subtitle: Text('${inv['customer_name']} · ${inv['invoice_date']} · ${inv['payment_mode']}'),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(Formatters.currency(inv['total_amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800)),
                                    Text(inv['payment_status']?.toString() ?? '', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.brandPrimary)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class SalesRegistersScreen extends ConsumerStatefulWidget {
  const SalesRegistersScreen({super.key});

  @override
  ConsumerState<SalesRegistersScreen> createState() => _SalesRegistersScreenState();
}

class _SalesRegistersScreenState extends ConsumerState<SalesRegistersScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/pos/registers');
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Register')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (_, idx) {
                final r = _items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(r['register_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${r['branch_name'] ?? ''} · Cash: ${Formatters.currency(r['cash_sales'] as num?)} · UPI: ${Formatters.currency(r['upi_sales'] as num?)}'),
                    trailing: Text(r['status']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                  ),
                );
              },
            ),
    );
  }
}

class SalesExchangesScreen extends ConsumerStatefulWidget {
  const SalesExchangesScreen({super.key});

  @override
  ConsumerState<SalesExchangesScreen> createState() => _SalesExchangesScreenState();
}

class _SalesExchangesScreenState extends ConsumerState<SalesExchangesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/pos/exchanges');
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Exchanges')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No sales exchanges recorded.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (_, idx) {
                    final ex = _items[idx];
                    return Card(
                      child: ListTile(
                        title: Text(ex['exchange_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${ex['invoice_no']} · ${ex['customer_name']}'),
                        trailing: Text(ex['status']?.toString() ?? ''),
                      ),
                    );
                  },
                ),
    );
  }
}

class PaymentTransactionsScreen extends ConsumerStatefulWidget {
  const PaymentTransactionsScreen({super.key, required this.txnType});

  final String txnType;

  @override
  ConsumerState<PaymentTransactionsScreen> createState() => _PaymentTransactionsScreenState();
}

class _PaymentTransactionsScreenState extends ConsumerState<PaymentTransactionsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/payments', extraQuery: {'txnType': widget.txnType});
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.txnType.replaceAll('_', ' '))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No transactions recorded.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (_, idx) {
                    final p = _items[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(p['txn_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${p['party_name'] ?? ''} · ${p['txn_date']} · ${p['payment_mode']}'),
                        trailing: Text(Formatters.currency(p['amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                      ),
                    );
                  },
                ),
    );
  }
}

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/expenses');
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (_, idx) {
                final e = _items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(e['expense_type_name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${e['expense_no']} · ${e['vendor_name'] ?? ''} · ${e['expense_date']}'),
                    trailing: Text(Formatters.currency(e['amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.error)),
                  ),
                );
              },
            ),
    );
  }
}
