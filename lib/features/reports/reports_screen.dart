import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/erp_sidebar_drawer.dart';
import '../authentication/auth_provider.dart';

const _reportTabs = {
  'Sales': [
    ('daily-sales-summary', 'Daily Sales Summary'),
    ('sales-item-register', 'Sales and Item Register'),
    ('sales-item-register-brand', 'Sales & Item Brand Wise'),
    ('sales-return-item-register', 'Sales Return Item Register'),
    ('sales-summary-brand', 'Sales Summary Brand Wise'),
  ],
  'Purchase': [
    ('purchase-summary', 'Purchase Summary'),
    ('purchase-item-register', 'Purchase Item Register'),
  ],
  'Inventory': [
    ('stock-summary', 'Stock Summary'),
    ('low-stock-alert', 'Low Stock Alert'),
    ('stock-movements', 'Stock Movements'),
  ],
  'Other': [
    ('expense-summary', 'Expense Summary'),
    ('customer-loyalty-summary', 'Customer Loyalty Summary'),
    ('payment-mode-summary', 'Payment Mode Summary'),
  ],
  'Vasy': [
    ('vasy-gst-summary', 'GST Tax Summary'),
    ('vasy-daybook', 'Vasy Daybook Ledger'),
  ],
};

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _activeTab = 'Sales';
  String _selectedReport = 'daily-sales-summary';
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_run);
  }

  Future<void> _run() async {
    setState(() => _loading = true);
    try {
      final auth = ref.read(authProvider);
      final res = await ref.read(authProvider.notifier).repo.listRecords(
        '/reports/run',
        extraQuery: {
          'report': _selectedReport,
          if (auth.activeBranchId != null) 'branchId': auth.activeBranchId,
        },
      );
      if (mounted) {
        setState(() {
          _rows = List<Map<String, dynamic>>.from(res['rows'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subReports = _reportTabs[_activeTab]!;

    return Scaffold(
      drawer: const ErpSidebarDrawer(),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Reports Center'),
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _reportTabs.keys.map((tab) {
                final selected = tab == _activeTab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tab),
                    selected: selected,
                    selectedColor: AppColors.brandPrimary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.primaryText,
                      fontWeight: FontWeight.w800,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _activeTab = tab;
                        _selectedReport = _reportTabs[tab]!.first.$1;
                      });
                      _run();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedReport,
              decoration: const InputDecoration(labelText: 'Select Report'),
              items: subReports
                  .map((r) => DropdownMenuItem(value: r.$1, child: Text(r.$2)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _selectedReport = v);
                  _run();
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _rows.isEmpty
                    ? const Center(child: Text('No report records found.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _rows.length,
                        itemBuilder: (_, idx) {
                          final row = _rows[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: row.entries
                                    .map(
                                      (e) => Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(e.key.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 11, color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
                                            Text('${e.value ?? '—'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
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
