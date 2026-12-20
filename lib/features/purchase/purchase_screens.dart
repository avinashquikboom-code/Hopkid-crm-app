import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../authentication/auth_provider.dart';

class PurchaseListScreen extends ConsumerStatefulWidget {
  const PurchaseListScreen({super.key});

  @override
  ConsumerState<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends ConsumerState<PurchaseListScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords('/purchases');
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
      appBar: AppBar(title: const Text('Purchase List')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _items.isEmpty
                ? const Center(child: Text('No purchase bills found.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (_, idx) {
                      final p = _items[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Remix.shopping_bag_3_line, color: AppColors.brandPrimary),
                          title: Text(p['bill_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${p['supplier_name']} · ${p['purchase_date']}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(Formatters.currency(p['total_amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800)),
                              Text(p['payment_status']?.toString() ?? '', style: const TextStyle(fontSize: 11, color: AppColors.brandSecondary, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

class PurchaseReturnListScreen extends ConsumerStatefulWidget {
  const PurchaseReturnListScreen({super.key});

  @override
  ConsumerState<PurchaseReturnListScreen> createState() => _PurchaseReturnListScreenState();
}

class _PurchaseReturnListScreenState extends ConsumerState<PurchaseReturnListScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords('/purchases/returns');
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
      appBar: AppBar(title: const Text('Purchase Return List')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No purchase returns recorded.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (_, idx) {
                    final r = _items[idx];
                    return Card(
                      child: ListTile(
                        title: Text(r['return_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${r['supplier_name']} · ${r['return_date']}'),
                        trailing: Text(Formatters.currency(r['total_amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    );
                  },
                ),
    );
  }
}
