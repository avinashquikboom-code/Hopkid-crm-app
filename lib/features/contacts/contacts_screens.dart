import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../authentication/auth_provider.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords('/contacts/customers', search: _search, pageSize: 50);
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

  Future<void> _showHistory(int id) async {
    final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/contacts/customers/$id/history');
    if (!mounted) return;
    final c = Map<String, dynamic>.from(res['item'] as Map);
    final invoices = List<Map<String, dynamic>>.from(res['invoices'] ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            Text(c['name']?.toString() ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            Text('${c['mobile']} · ${c['membership_tier'] ?? 'Silver'} Member', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Loyalty: ${c['loyalty_points'] ?? 0} pts', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandPrimary)),
                Text('Credits: ${Formatters.currency(c['credit_balance'] as num?)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                Text('Due: ${Formatters.currency(c['due_payment'] as num?)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.error)),
              ],
            ),
            const Divider(height: 24),
            const Text('Purchase History', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            if (invoices.isEmpty)
              const Text('No invoices recorded yet.')
            else
              ...invoices.map((inv) => Card(
                    child: ListTile(
                      title: Text(inv['invoice_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('${inv['invoice_date']} · ${inv['payment_mode']}'),
                      trailing: Text(Formatters.currency(inv['total_amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Future<void> _openForm([Map<String, dynamic>? existing]) async {
    final nameCtrl = TextEditingController(text: existing?['name']?.toString() ?? '');
    final mobileCtrl = TextEditingController(text: existing?['mobile']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: existing?['email']?.toString() ?? '');
    final cityCtrl = TextEditingController(text: existing?['city']?.toString() ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(existing == null ? 'Add Customer' : 'Edit Customer', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Customer Name *')),
            const SizedBox(height: 10),
            TextField(controller: mobileCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile Number *')),
            const SizedBox(height: 10),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 10),
            TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City')),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || mobileCtrl.text.trim().isEmpty) return;
                final repo = ref.read(authProvider.notifier).repo;
                final body = {
                  'name': nameCtrl.text.trim(),
                  'mobile': mobileCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'city': cityCtrl.text.trim(),
                };
                if (existing == null) {
                  await repo.createRecord('/contacts/customers', body);
                } else {
                  await repo.updateRecord('/contacts/customers', existing['id'] as int, body);
                }
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: const Text('Save Customer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_customers',
        onPressed: () => _openForm(),
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Remix.user_add_line),
        label: const Text('Add'),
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
                hintText: 'Search customer name or mobile...',
                prefixIcon: Icon(Remix.search_line),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: _items.length,
                    itemBuilder: (_, idx) {
                      final c = _items[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () => _showHistory(c['id'] as int),
                          title: Text(c['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${c['mobile']} · ${c['membership_tier'] ?? 'Silver'} · Pts: ${c['loyalty_points'] ?? 0}'),
                          trailing: IconButton(
                            icon: const Icon(Remix.edit_line, size: 18),
                            onPressed: () => _openForm(c),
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

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords('/contacts/suppliers', pageSize: 50);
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
      appBar: AppBar(title: const Text('Suppliers')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (_, idx) {
                final s = _items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(s['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${s['company_name'] ?? ''} · ${s['phone'] ?? ''}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Payable', style: TextStyle(fontSize: 10, color: AppColors.secondaryText)),
                        Text(Formatters.currency(s['payable_balance'] as num?), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.error)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
