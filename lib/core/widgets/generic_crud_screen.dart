import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../features/authentication/auth_provider.dart';

class CrudField {
  const CrudField({
    required this.key,
    required this.label,
    this.required = false,
    this.isNumber = false,
    this.options,
    this.defaultValue,
  });

  final String key;
  final String label;
  final bool required;
  final bool isNumber;
  final List<String>? options;
  final dynamic defaultValue;
}

class CrudConfig {
  const CrudConfig({
    required this.slug,
    required this.title,
    required this.endpoint,
    required this.permissionModule,
    required this.primaryKey,
    required this.subtitleKey,
    this.trailingKey,
    this.trailingIsCurrency = false,
    this.hasActiveToggle = true,
    required this.fields,
  });

  final String slug;
  final String title;
  final String endpoint;
  final String permissionModule;
  final String primaryKey;
  final String subtitleKey;
  final String? trailingKey;
  final bool trailingIsCurrency;
  final bool hasActiveToggle;
  final List<CrudField> fields;
}

final Map<String, CrudConfig> crudConfigs = {
  'branches': const CrudConfig(
    slug: 'branches',
    title: 'Branches',
    endpoint: '/masters/branches',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'code',
    trailingKey: 'city',
    fields: [
      CrudField(key: 'code', label: 'Branch Code', required: true),
      CrudField(key: 'name', label: 'Branch Name', required: true),
      CrudField(key: 'type', label: 'Type', options: ['Retail Store', 'Warehouse'], defaultValue: 'Retail Store'),
      CrudField(key: 'phone', label: 'Phone'),
      CrudField(key: 'city', label: 'City'),
      CrudField(key: 'gstin', label: 'GSTIN'),
    ],
  ),
  'employees': const CrudConfig(
    slug: 'employees',
    title: 'Employees',
    endpoint: '/masters/employees',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'designation',
    trailingKey: 'salary',
    trailingIsCurrency: true,
    fields: [
      CrudField(key: 'code', label: 'Employee Code', required: true),
      CrudField(key: 'name', label: 'Full Name', required: true),
      CrudField(key: 'phone', label: 'Phone'),
      CrudField(key: 'designation', label: 'Designation', defaultValue: 'Sales Executive'),
      CrudField(key: 'commission_rate', label: 'Commission %', isNumber: true, defaultValue: 2),
      CrudField(key: 'salary', label: 'Monthly Salary', isNumber: true, defaultValue: 20000),
    ],
  ),
  'tax-groups': const CrudConfig(
    slug: 'tax-groups',
    title: 'Tax Groups',
    endpoint: '/masters/tax-groups',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'description',
    trailingKey: 'rate',
    fields: [
      CrudField(key: 'name', label: 'Tax Group Name', required: true),
      CrudField(key: 'rate', label: 'Total Rate (%)', isNumber: true, required: true),
      CrudField(key: 'cgst', label: 'CGST (%)', isNumber: true),
      CrudField(key: 'sgst', label: 'SGST (%)', isNumber: true),
      CrudField(key: 'igst', label: 'IGST (%)', isNumber: true),
    ],
  ),
  'coupons': const CrudConfig(
    slug: 'coupons',
    title: 'Coupons',
    endpoint: '/masters/coupons',
    permissionModule: 'masters',
    primaryKey: 'code',
    subtitleKey: 'name',
    trailingKey: 'discount_value',
    fields: [
      CrudField(key: 'code', label: 'Coupon Code', required: true),
      CrudField(key: 'name', label: 'Campaign Name', required: true),
      CrudField(key: 'discount_type', label: 'Type', options: ['PERCENT', 'FLAT'], defaultValue: 'PERCENT'),
      CrudField(key: 'discount_value', label: 'Discount Value', isNumber: true, required: true),
      CrudField(key: 'min_bill_amount', label: 'Min Bill Amount', isNumber: true, defaultValue: 0),
    ],
  ),
  'loyalty-rules': const CrudConfig(
    slug: 'loyalty-rules',
    title: 'Loyalty Rules',
    endpoint: '/masters/loyalty-rules',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'tier_name',
    trailingKey: 'points_per_100',
    fields: [
      CrudField(key: 'name', label: 'Rule Name', required: true),
      CrudField(key: 'tier_name', label: 'Tier Name', defaultValue: 'Standard'),
      CrudField(key: 'points_per_100', label: 'Points per ₹100', isNumber: true, defaultValue: 2),
      CrudField(key: 'redeem_value_per_point', label: '₹ per Point', isNumber: true, defaultValue: 1),
    ],
  ),
  'expense-types': const CrudConfig(
    slug: 'expense-types',
    title: 'Expense Types',
    endpoint: '/masters/expense-types',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'category',
    fields: [
      CrudField(key: 'name', label: 'Expense Type', required: true),
      CrudField(key: 'category', label: 'Category', defaultValue: 'Operational'),
      CrudField(key: 'description', label: 'Description'),
    ],
  ),
  'additional-charges': const CrudConfig(
    slug: 'additional-charges',
    title: 'Additional Charges',
    endpoint: '/masters/additional-charges',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'charge_type',
    trailingKey: 'amount',
    trailingIsCurrency: true,
    fields: [
      CrudField(key: 'name', label: 'Charge Name', required: true),
      CrudField(key: 'charge_type', label: 'Type', options: ['FIXED', 'PERCENT'], defaultValue: 'FIXED'),
      CrudField(key: 'amount', label: 'Amount', isNumber: true, required: true),
    ],
  ),
  'banks': const CrudConfig(
    slug: 'banks',
    title: 'Banks',
    endpoint: '/masters/banks',
    permissionModule: 'masters',
    primaryKey: 'name',
    subtitleKey: 'account_number',
    trailingKey: 'current_balance',
    trailingIsCurrency: true,
    fields: [
      CrudField(key: 'name', label: 'Bank Name', required: true),
      CrudField(key: 'account_name', label: 'Account Name', required: true),
      CrudField(key: 'account_number', label: 'Account Number', required: true),
      CrudField(key: 'ifsc', label: 'IFSC Code'),
      CrudField(key: 'upi_id', label: 'UPI ID'),
      CrudField(key: 'current_balance', label: 'Current Balance', isNumber: true, defaultValue: 0),
    ],
  ),
  'brands': const CrudConfig(
    slug: 'brands',
    title: 'Brands',
    endpoint: '/masters/brands',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'code',
    fields: [
      CrudField(key: 'name', label: 'Brand Name', required: true),
      CrudField(key: 'code', label: 'Brand Code'),
      CrudField(key: 'description', label: 'Description'),
    ],
  ),
  'departments': const CrudConfig(
    slug: 'departments',
    title: 'Departments',
    endpoint: '/masters/departments',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'code',
    fields: [
      CrudField(key: 'name', label: 'Department Name', required: true),
      CrudField(key: 'code', label: 'Code'),
      CrudField(key: 'description', label: 'Description'),
    ],
  ),
  'colors': const CrudConfig(
    slug: 'colors',
    title: 'Colors',
    endpoint: '/masters/colors',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'hex_code',
    fields: [
      CrudField(key: 'name', label: 'Color Name', required: true),
      CrudField(key: 'hex_code', label: 'Hex Code', required: true, defaultValue: '#3BA38B'),
      CrudField(key: 'code', label: 'Short Code'),
    ],
  ),
  'sizes': const CrudConfig(
    slug: 'sizes',
    title: 'Sizes',
    endpoint: '/masters/sizes',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'code',
    fields: [
      CrudField(key: 'name', label: 'Size Name', required: true),
      CrudField(key: 'code', label: 'Size Code'),
      CrudField(key: 'sort_order', label: 'Sort Order', isNumber: true, defaultValue: 1),
    ],
  ),
  'size-groups': const CrudConfig(
    slug: 'size-groups',
    title: 'Size Groups',
    endpoint: '/masters/size-groups',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'description',
    fields: [
      CrudField(key: 'name', label: 'Size Group Name', required: true),
      CrudField(key: 'description', label: 'Description'),
    ],
  ),
  'categories': const CrudConfig(
    slug: 'categories',
    title: 'Categories',
    endpoint: '/masters/categories',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'code',
    fields: [
      CrudField(key: 'name', label: 'Category Name', required: true),
      CrudField(key: 'code', label: 'Code'),
      CrudField(key: 'description', label: 'Description'),
    ],
  ),
  'sub-categories': const CrudConfig(
    slug: 'sub-categories',
    title: 'Sub Categories',
    endpoint: '/masters/sub-categories',
    permissionModule: 'inventory',
    primaryKey: 'name',
    subtitleKey: 'code',
    trailingKey: 'commission_percent',
    fields: [
      CrudField(key: 'name', label: 'Sub Category Name', required: true),
      CrudField(key: 'code', label: 'Code'),
      CrudField(key: 'commission_percent', label: 'Commission %', isNumber: true, defaultValue: 2.5),
    ],
  ),
  'not-found-register': const CrudConfig(
    slug: 'not-found-register',
    title: 'Not Found Register',
    endpoint: '/inventory/not-found-register',
    permissionModule: 'inventory',
    primaryKey: 'product_name',
    subtitleKey: 'barcode',
    trailingKey: 'status',
    hasActiveToggle: false,
    fields: [
      CrudField(key: 'product_name', label: 'Product Name', required: true),
      CrudField(key: 'barcode', label: 'Barcode'),
      CrudField(key: 'qty_requested', label: 'Qty Requested', isNumber: true, defaultValue: 1),
      CrudField(key: 'status', label: 'Status', options: ['OPEN', 'ORDERED', 'RESOLVED'], defaultValue: 'OPEN'),
    ],
  ),
  'crm-discounts': const CrudConfig(
    slug: 'crm-discounts',
    title: 'CRM Discounts',
    endpoint: '/inventory/crm-discounts',
    permissionModule: 'crm',
    primaryKey: 'name',
    subtitleKey: 'code',
    trailingKey: 'value',
    fields: [
      CrudField(key: 'name', label: 'Campaign Name', required: true),
      CrudField(key: 'code', label: 'Discount Code', required: true),
      CrudField(key: 'discount_type', label: 'Type', options: ['PERCENT', 'FLAT'], defaultValue: 'PERCENT'),
      CrudField(key: 'value', label: 'Value', isNumber: true, required: true),
    ],
  ),
  'vouchers': const CrudConfig(
    slug: 'vouchers',
    title: 'Gift Vouchers',
    endpoint: '/vouchers',
    permissionModule: 'gift_cards',
    primaryKey: 'title',
    subtitleKey: 'code',
    trailingKey: 'balance_value',
    trailingIsCurrency: true,
    hasActiveToggle: false,
    fields: [
      CrudField(key: 'code', label: 'Voucher Code', required: true),
      CrudField(key: 'title', label: 'Title', required: true),
      CrudField(key: 'initial_value', label: 'Initial Value (₹)', isNumber: true, required: true),
      CrudField(key: 'balance_value', label: 'Balance Value (₹)', isNumber: true, required: true),
      CrudField(key: 'expiry_date', label: 'Expiry Date (YYYY-MM-DD)'),
    ],
  ),
  'voucher-styles': const CrudConfig(
    slug: 'voucher-styles',
    title: 'Voucher Styles',
    endpoint: '/voucher-styles',
    permissionModule: 'gift_cards',
    primaryKey: 'name',
    subtitleKey: 'template_code',
    fields: [
      CrudField(key: 'name', label: 'Style Name', required: true),
      CrudField(key: 'template_code', label: 'Template Code', required: true),
      CrudField(key: 'header_text', label: 'Header Text'),
      CrudField(key: 'footer_text', label: 'Footer Text'),
    ],
  ),
};

class GenericCrudScreen extends ConsumerStatefulWidget {
  const GenericCrudScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<GenericCrudScreen> createState() => _GenericCrudScreenState();
}

class _GenericCrudScreenState extends ConsumerState<GenericCrudScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String _search = '';
  String _activeFilter = '';

  CrudConfig get _cfg => crudConfigs[widget.slug]!;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords(
            _cfg.endpoint,
            search: _search,
            active: _activeFilter,
            pageSize: 50,
          );
      if (!mounted) return;
      setState(() {
        _items = List<Map<String, dynamic>>.from(res['items'] ?? []);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([Map<String, dynamic>? existing]) async {
    final formKey = GlobalKey<FormState>();
    final controllers = <String, TextEditingController>{};
    final selectValues = <String, String>{};

    for (final f in _cfg.fields) {
      final val = existing?[f.key] ?? f.defaultValue ?? '';
      if (f.options != null) {
        selectValues[f.key] = val.toString().isNotEmpty ? val.toString() : f.options!.first;
      } else {
        controllers[f.key] = TextEditingController(text: val.toString());
      }
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? 'Add ${_cfg.title}' : 'Edit ${_cfg.title}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                ..._cfg.fields.map((f) {
                  if (f.options != null) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DropdownButtonFormField<String>(
                        initialValue: selectValues[f.key],
                        decoration: InputDecoration(labelText: f.label),
                        items: f.options!
                            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) selectValues[f.key] = v;
                        },
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextFormField(
                      controller: controllers[f.key],
                      keyboardType: f.isNumber ? TextInputType.number : TextInputType.text,
                      decoration: InputDecoration(labelText: f.label),
                      validator: f.required
                          ? (v) => (v == null || v.trim().isEmpty) ? '${f.label} is required' : null
                          : null,
                    ),
                  );
                }),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final payload = <String, dynamic>{};
                    for (final f in _cfg.fields) {
                      if (f.options != null) {
                        payload[f.key] = selectValues[f.key];
                      } else {
                        final raw = controllers[f.key]!.text.trim();
                        payload[f.key] = f.isNumber ? (num.tryParse(raw) ?? 0) : raw;
                      }
                    }
                    final repo = ref.read(authProvider.notifier).repo;
                    if (existing == null) {
                      await repo.createRecord(_cfg.endpoint, payload);
                    } else {
                      await repo.updateRecord(_cfg.endpoint, existing['id'] as int, payload);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    _load();
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Map<String, dynamic> row) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete "${row[_cfg.primaryKey]}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authProvider.notifier).repo.deleteRecord(_cfg.endpoint, row['id'] as int);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final canCreate = auth.hasPermission(_cfg.permissionModule, 'canCreate');
    final canEdit = auth.hasPermission(_cfg.permissionModule, 'canEdit');
    final canDelete = auth.hasPermission(_cfg.permissionModule, 'canDelete');

    return Scaffold(
      appBar: AppBar(title: Text(_cfg.title)),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              heroTag: 'fab_crud_${widget.slug}',
              onPressed: () => _openForm(),
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: Colors.white,
              icon: const Icon(Remix.add_line),
              label: const Text('Add'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) {
                      _search = v;
                      _load();
                    },
                    decoration: InputDecoration(
                      hintText: 'Search ${_cfg.title.toLowerCase()}...',
                      prefixIcon: const Icon(Remix.search_line),
                    ),
                  ),
                ),
                if (_cfg.hasActiveToggle) ...[
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _activeFilter,
                    items: const [
                      DropdownMenuItem(value: '', child: Text('All')),
                      DropdownMenuItem(value: '1', child: Text('Active')),
                      DropdownMenuItem(value: '0', child: Text('Inactive')),
                    ],
                    onChanged: (v) {
                      setState(() => _activeFilter = v ?? '');
                      _load();
                    },
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                      ? const Center(child: Text('No records found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                          itemCount: _items.length,
                          itemBuilder: (ctx, idx) {
                            final row = _items[idx];
                            final trailing = _cfg.trailingKey != null ? row[_cfg.trailingKey] : null;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(
                                  row[_cfg.primaryKey]?.toString() ?? '',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                                subtitle: Text(
                                  row[_cfg.subtitleKey]?.toString() ?? '',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (trailing != null)
                                      Text(
                                        _cfg.trailingIsCurrency
                                            ? Formatters.currency(trailing as num?)
                                            : trailing.toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.brandSecondary,
                                        ),
                                      ),
                                    if (canEdit)
                                      IconButton(
                                        icon: const Icon(Remix.edit_line, size: 18),
                                        onPressed: () => _openForm(row),
                                      ),
                                    if (canDelete)
                                      IconButton(
                                        icon: const Icon(Remix.delete_bin_line, size: 18, color: AppColors.error),
                                        onPressed: () => _confirmDelete(row),
                                      ),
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
