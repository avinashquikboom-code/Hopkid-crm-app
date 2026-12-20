import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/erp_sidebar_drawer.dart';
import '../authentication/auth_provider.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  List<Map<String, dynamic>> _products = [];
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
      final res = await ref.read(authProvider.notifier).repo.listRecords(
            '/inventory/products',
            search: _search,
            pageSize: 50,
          );
      if (!mounted) return;
      setState(() {
        _products = List<Map<String, dynamic>>.from(res['items'] ?? []);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showDetails(int productId) async {
    final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/inventory/products/$productId');
    if (!mounted) return;
    final p = Map<String, dynamic>.from(res['item'] as Map);
    final variants = List<Map<String, dynamic>>.from(res['variants'] ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            Text(p['name']?.toString() ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('SKU: ${p['sku']} · Barcode: ${p['barcode']}', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('MRP: ${Formatters.currency(p['mrp'] as num?)}'),
                Text('Selling: ${Formatters.currency(p['selling_price'] as num?)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
              ],
            ),
            const Divider(height: 24),
            const Text('Variants & Warehouse Stock', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ...variants.map(
              (v) => Card(
                child: ListTile(
                  title: Text(v['item_code']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  subtitle: Text('${v['color_name'] ?? '—'} / ${v['size_name'] ?? '—'} · ${v['barcode']}', style: const TextStyle(fontSize: 12)),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.mintPastel,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Qty: ${v['stock_qty']}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary, fontSize: 12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateProduct() async {
    final nameCtrl = TextEditingController();
    final skuCtrl = TextEditingController(text: 'HK-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}');
    final barcodeCtrl = TextEditingController(text: '8901001${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}');
    final mrpCtrl = TextEditingController(text: '999');
    final sellCtrl = TextEditingController(text: '899');
    final stockCtrl = TextEditingController(text: '15');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add Product', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Name *')),
              const SizedBox(height: 10),
              TextField(controller: skuCtrl, decoration: const InputDecoration(labelText: 'SKU *')),
              const SizedBox(height: 10),
              TextField(controller: barcodeCtrl, decoration: const InputDecoration(labelText: 'Barcode *')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: mrpCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'MRP (₹)'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: sellCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Selling (₹)'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock'))),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await ref.read(authProvider.notifier).repo.createRecord('/inventory/products', {
                    'name': nameCtrl.text.trim(),
                    'sku': skuCtrl.text.trim(),
                    'barcode': barcodeCtrl.text.trim(),
                    'mrp': num.tryParse(mrpCtrl.text) ?? 0,
                    'selling_price': num.tryParse(sellCtrl.text) ?? 0,
                    'purchase_price': ((num.tryParse(sellCtrl.text) ?? 0) * 0.55).round(),
                    'stock_qty': int.tryParse(stockCtrl.text) ?? 0,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                  _load();
                },
                child: const Text('Save Product'),
              ),
            ],
          ),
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
        title: const Text('Inventory & Products'),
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
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_products',
        onPressed: _openCreateProduct,
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Remix.add_line),
        label: const Text('Add Product'),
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
                hintText: 'Search product name, SKU or barcode...',
                prefixIcon: Icon(Remix.search_line),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _products.isEmpty
                      ? const Center(child: Text('No products found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                          itemCount: _products.length,
                          itemBuilder: (ctx, idx) {
                            final p = _products[idx];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                onTap: () => _showDetails(p['id'] as int),
                                title: Text(p['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                                subtitle: Text('${p['sku']} · ${p['brand_name'] ?? 'Hopkid'} · Stock: ${p['total_stock'] ?? 0}', style: const TextStyle(fontSize: 12)),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(Formatters.currency(p['selling_price'] as num?), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                                    Text('MRP ${Formatters.currency(p['mrp'] as num?)}', style: const TextStyle(fontSize: 10, color: AppColors.secondaryText)),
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

class StockVerificationScreen extends ConsumerStatefulWidget {
  const StockVerificationScreen({super.key});

  @override
  ConsumerState<StockVerificationScreen> createState() => _StockVerificationScreenState();
}

class _StockVerificationScreenState extends ConsumerState<StockVerificationScreen> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/inventory/stock-verifications');
      if (mounted) {
        setState(() {
          _list = List<Map<String, dynamic>>.from(res['items'] ?? []);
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
      appBar: AppBar(title: const Text('Stock Verification')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(child: Text('No stock verifications recorded yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _list.length,
                  itemBuilder: (_, idx) {
                    final sv = _list[idx];
                    return Card(
                      child: ListTile(
                        title: Text(sv['verification_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${sv['verification_date']} · Variance: ${sv['variance_qty']}'),
                        trailing: Text(sv['status']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                      ),
                    );
                  },
                ),
    );
  }
}
