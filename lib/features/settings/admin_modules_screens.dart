import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../authentication/auth_provider.dart';

class VariantStockScreen extends ConsumerStatefulWidget {
  const VariantStockScreen({super.key});

  @override
  ConsumerState<VariantStockScreen> createState() => _VariantStockScreenState();
}

class _VariantStockScreenState extends ConsumerState<VariantStockScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load([String q = '']) async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/inventory/variants/search', extraQuery: {'q': q});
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
      appBar: AppBar(title: const Text('Variant Stock Levels')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: _load,
              decoration: const InputDecoration(hintText: 'Filter SKU or barcode...', prefixIcon: Icon(Remix.search_line)),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _items.length,
                    itemBuilder: (_, idx) {
                      final v = _items[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(v['product_name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${v['item_code']} · ${v['color_name'] ?? ''} / ${v['size_name'] ?? ''}'),
                          trailing: Chip(
                            label: Text('Stock: ${v['stock_qty']}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                            backgroundColor: AppColors.mintPastel,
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

class BarcodeUtilityScreen extends ConsumerStatefulWidget {
  const BarcodeUtilityScreen({super.key});

  @override
  ConsumerState<BarcodeUtilityScreen> createState() => _BarcodeUtilityScreenState();
}

class _BarcodeUtilityScreenState extends ConsumerState<BarcodeUtilityScreen> {
  List<Map<String, dynamic>> _variants = [];
  Map<String, dynamic>? _selected;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/inventory/variants/search');
      if (mounted) {
        final items = List<Map<String, dynamic>>.from(res['items'] ?? []);
        setState(() {
          _variants = items;
          if (items.isNotEmpty) _selected = items.first;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Barcode Utility')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_variants.isNotEmpty)
              DropdownButtonFormField<int>(
                initialValue: _selected?['id'] as int?,
                decoration: const InputDecoration(labelText: 'Select Variant'),
                items: _variants
                    .map((v) => DropdownMenuItem<int>(
                          value: v['id'] as int,
                          child: Text('${v['product_name']} (${v['item_code']})'),
                        ))
                    .toList(),
                onChanged: (id) => setState(() => _selected = _variants.firstWhere((v) => v['id'] == id)),
              ),
            const SizedBox(height: 24),
            if (_selected != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text('HOPKID RETAIL', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                      const SizedBox(height: 6),
                      Text(_selected!['product_name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(border: Border.all(color: AppColors.border)),
                        child: Text('*${_selected!['barcode']}*', style: const TextStyle(fontFamily: 'monospace', fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
                      ),
                      const SizedBox(height: 10),
                      Text('MRP: ${Formatters.currency(_selected!['mrp'] as num?)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key, this.rightsMode = false});

  final bool rightsMode;

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords(widget.rightsMode ? '/roles' : '/users');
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
      appBar: AppBar(title: Text(widget.rightsMode ? 'User Rights & Roles' : 'User Creation')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (_, idx) {
                final item = _items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(item['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(widget.rightsMode ? (item['description']?.toString() ?? '') : '${item['username']} · ${item['role_name']}'),
                    trailing: widget.rightsMode
                        ? Text('${(item['permissions'] as List?)?.length ?? 0} modules', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.brandSecondary))
                        : Text(item['active'] == 1 ? 'Active' : 'Inactive', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                );
              },
            ),
    );
  }
}

class SettingsConfigScreen extends ConsumerStatefulWidget {
  const SettingsConfigScreen({super.key, required this.settingKey});

  final String settingKey;

  @override
  ConsumerState<SettingsConfigScreen> createState() => _SettingsConfigScreenState();
}

class _SettingsConfigScreenState extends ConsumerState<SettingsConfigScreen> {
  Map<String, dynamic> _config = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/settings');
      if (mounted) {
        final all = Map<String, dynamic>.from(res['settings'] ?? {});
        setState(() {
          _config = Map<String, dynamic>.from(all[widget.settingKey] ?? {});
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
      appBar: AppBar(title: Text(widget.settingKey.replaceAll('_', ' ').toUpperCase())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ..._config.entries.map(
                  (e) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: e.value is bool
                        ? SwitchListTile(
                            title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w800)),
                            value: e.value as bool,
                            activeThumbColor: AppColors.brandPrimary,
                            onChanged: (v) => setState(() => _config[e.key] = v),
                          )
                        : ListTile(
                            title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w800)),
                            subtitle: Text('${e.value}'),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).repo.putAction('/settings/${widget.settingKey}', {'value': _config});
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));
                    }
                  },
                  child: const Text('Save Settings'),
                ),
              ],
            ),
    );
  }
}

class WebhooksScreen extends ConsumerStatefulWidget {
  const WebhooksScreen({super.key});

  @override
  ConsumerState<WebhooksScreen> createState() => _WebhooksScreenState();
}

class _WebhooksScreenState extends ConsumerState<WebhooksScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords('/webhooks');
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
      appBar: AppBar(title: const Text('Webhooks')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (_, idx) {
                final w = _items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(w['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${w['event_type']} · ${w['http_method']} ${w['callback_url']}'),
                    trailing: TextButton(
                      onPressed: () async {
                        final res = await ref.read(authProvider.notifier).repo.postAction('/webhooks/${w['id']}/test', {});
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Test: ${res['log']?['status']} (${res['log']?['response_status']})')),
                          );
                        }
                      },
                      child: const Text('Test'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class EcomOrdersScreen extends ConsumerStatefulWidget {
  const EcomOrdersScreen({super.key});

  @override
  ConsumerState<EcomOrdersScreen> createState() => _EcomOrdersScreenState();
}

class _EcomOrdersScreenState extends ConsumerState<EcomOrdersScreen> {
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
      final res = await ref.read(authProvider.notifier).repo.listRecords('/ecommerce/orders');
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
      appBar: AppBar(title: const Text('HK E-Commerce Orders')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (_, idx) {
                final o = _items[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(o['order_no']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${o['customer_name']} · ${o['order_date']} · ${o['fulfillment_status']}'),
                    trailing: Text(Formatters.currency(o['total_amount'] as num?), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                  ),
                );
              },
            ),
    );
  }
}

class ManageVariantOpsScreen extends ConsumerStatefulWidget {
  const ManageVariantOpsScreen({super.key, required this.mode});

  final String mode;

  @override
  ConsumerState<ManageVariantOpsScreen> createState() => _ManageVariantOpsScreenState();
}

class _ManageVariantOpsScreenState extends ConsumerState<ManageVariantOpsScreen> {
  List<Map<String, dynamic>> _variants = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords('/inventory/variants/search');
      if (mounted) {
        setState(() {
          _variants = List<Map<String, dynamic>>.from(res['items'] ?? []);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.mode == 'barcode'
        ? 'Manual Barcode Entry'
        : widget.mode == 'mrp'
            ? 'MRP Change'
            : 'Barcode Commission';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _variants.length,
              itemBuilder: (_, idx) {
                final v = _variants[idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(v['product_name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${v['item_code']} · Barcode: ${v['barcode']}'),
                    trailing: Text(
                      widget.mode == 'mrp'
                          ? Formatters.currency(v['mrp'] as num?)
                          : widget.mode == 'commission'
                              ? '${v['commission_percent']}%'
                              : v['barcode']?.toString() ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
