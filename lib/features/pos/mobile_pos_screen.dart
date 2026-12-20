import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../authentication/auth_provider.dart';

class _PosCartLine {
  _PosCartLine({
    required this.variantId,
    required this.itemCode,
    required this.productName,
    required this.mrp,
    required this.unitCost,
    required this.stockQty,
    required this.taxRate,
  });

  final int variantId;
  final String itemCode;
  final String productName;
  final double mrp;
  final double unitCost;
  final int stockQty;
  final double taxRate;
  int qty = 1;
  double discountPercent = 0;

  double get netAmount => qty * unitCost * (1 - discountPercent / 100);
}

class MobilePosScreen extends ConsumerStatefulWidget {
  const MobilePosScreen({super.key});

  @override
  ConsumerState<MobilePosScreen> createState() => _MobilePosScreenState();
}

class _MobilePosScreenState extends ConsumerState<MobilePosScreen> {
  final _searchCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();

  List<Map<String, dynamic>> _variants = [];
  List<Map<String, dynamic>> _salesmen = [];
  int? _salesmanId;
  String _orderType = 'WALK_IN';
  Map<String, dynamic>? _customer;
  final List<_PosCartLine> _cart = [];

  double _flatDiscount = 0;
  double _couponDiscount = 0;
  String _couponCode = '';
  double _voucherAmount = 0;
  String _voucherCode = '';
  double _redeemedCredits = 0;
  double _redeemedLoyalty = 0;

  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_initPos);
  }

  Future<void> _initPos() async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(authProvider.notifier).repo;
      final ctxRes = await repo.getRecordDetails('/pos/context');
      final varRes = await repo.listRecords('/inventory/variants/search');
      if (!mounted) return;
      setState(() {
        _salesmen = List<Map<String, dynamic>>.from(ctxRes['salesmen'] ?? []);
        if (_salesmen.isNotEmpty) _salesmanId = _salesmen.first['id'] as int?;
        _variants = List<Map<String, dynamic>>.from(varRes['items'] ?? []);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _searchVariants(String q) async {
    try {
      final res = await ref.read(authProvider.notifier).repo.listRecords(
        '/inventory/variants/search',
        extraQuery: {'q': q},
      );
      if (mounted) {
        setState(() => _variants = List<Map<String, dynamic>>.from(res['items'] ?? []));
      }
    } catch (_) {}
  }

  Future<void> _scanBarcode(String code) async {
    final clean = code.trim();
    if (clean.isEmpty) return;
    try {
      final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/inventory/variants/barcode/$clean');
      final item = Map<String, dynamic>.from(res['item'] as Map);
      _addVariant(item);
      _searchCtrl.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  Future<void> _lookupCustomer(String mobile) async {
    final clean = mobile.trim();
    if (clean.length < 8) return;
    try {
      final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/contacts/customers/by-mobile/$clean');
      if (mounted) {
        setState(() => _customer = Map<String, dynamic>.from(res['item'] as Map));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loaded customer: ${_customer!['name']}')),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _customer = null);
    }
  }

  void _addVariant(Map<String, dynamic> v) {
    final stock = (v['stock_qty'] as num?)?.toInt() ?? 0;
    if (stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${v['product_name']} is out of stock')),
      );
      return;
    }
    setState(() {
      final idx = _cart.indexWhere((c) => c.variantId == v['id']);
      if (idx >= 0) {
        if (_cart[idx].qty + 1 <= stock) {
          _cart[idx].qty++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Only $stock units available')),
          );
        }
      } else {
        _cart.add(
          _PosCartLine(
            variantId: v['id'] as int,
            itemCode: v['item_code']?.toString() ?? '',
            productName: v['product_name']?.toString() ?? '',
            mrp: (v['mrp'] as num?)?.toDouble() ?? 0,
            unitCost: (v['selling_price'] as num?)?.toDouble() ?? 0,
            stockQty: stock,
            taxRate: (v['tax_rate'] as num?)?.toDouble() ?? 0,
          ),
        );
      }
    });
  }

  int get _totalQty => _cart.fold(0, (s, c) => s + c.qty);
  double get _rawNet => _cart.fold(0.0, (s, c) => s + c.netAmount);
  double get _finalTotal {
    final val = (_rawNet - _flatDiscount - _couponDiscount - _redeemedCredits - _redeemedLoyalty - _voucherAmount);
    return (val < 0 ? 0 : val).roundToDouble();
  }

  void _clearBill() {
    setState(() {
      _cart.clear();
      _flatDiscount = 0;
      _couponDiscount = 0;
      _couponCode = '';
      _voucherAmount = 0;
      _voucherCode = '';
      _redeemedCredits = 0;
      _redeemedLoyalty = 0;
    });
  }

  Future<void> _checkout(String mode, {bool isHold = false, List<Map<String, dynamic>>? splitPayments}) async {
    if (_cart.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      final auth = ref.read(authProvider);
      final res = await ref.read(authProvider.notifier).repo.postAction('/pos/checkout', {
        'branch_id': auth.activeBranchId ?? 1,
        'financial_year': auth.financialYear,
        'order_type': _orderType,
        'customer_id': _customer?['id'],
        'salesman_id': _salesmanId,
        'status': isHold ? 'HOLD' : 'COMPLETED',
        'payment_mode': mode,
        'payments': ?splitPayments,
        'flat_discount': _flatDiscount,
        'coupon_code': _couponCode,
        'coupon_discount': _couponDiscount,
        'voucher_code': _voucherCode,
        'voucher_amount': _voucherAmount,
        'redeemed_credits': _redeemedCredits,
        'redeemed_loyalty': _redeemedLoyalty,
        'items': _cart
            .map((c) => {
                  'variant_id': c.variantId,
                  'qty': c.qty,
                  'mrp': c.mrp,
                  'unit_cost': c.unitCost,
                  'discount_percent': c.discountPercent,
                  'salesman_id': _salesmanId,
                })
            .toList(),
      });
      if (!mounted) return;
      final inv = Map<String, dynamic>.from(res['invoice'] as Map);
      _clearBill();
      _initPos();
      Navigator.of(context).maybePop();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(isHold ? 'Bill Held' : 'Invoice Generated'),
          content: Text(
            '${inv['invoice_no']}\nTotal: ${Formatters.currency(inv['total_amount'] as num?)}\nMode: ${inv['payment_mode']}',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _openCartSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Current Bill ($_totalQty items)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    TextButton(
                      onPressed: () {
                        _clearBill();
                        Navigator.pop(ctx);
                      },
                      child: const Text('Clear', style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    children: [
                      ..._cart.map(
                        (item) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            subtitle: Text('${item.itemCode} · ${Formatters.currency(item.unitCost)}', style: const TextStyle(fontSize: 11)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Remix.subtract_line, size: 18),
                                  onPressed: () {
                                    setState(() {
                                      if (item.qty > 1) {
                                        item.qty--;
                                      } else {
                                        _cart.remove(item);
                                      }
                                    });
                                    setSheetState(() {});
                                  },
                                ),
                                Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                IconButton(
                                  icon: const Icon(Remix.add_line, size: 18),
                                  onPressed: () {
                                    if (item.qty + 1 <= item.stockQty) {
                                      setState(() => item.qty++);
                                      setSheetState(() {});
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 24),
                      _SummaryRow('Subtotal', Formatters.currency(_rawNet)),
                      _SummaryRow('Coupon / Flat Discount', '-${Formatters.currency(_couponDiscount + _flatDiscount)}'),
                      _SummaryRow('Credits / Loyalty / Voucher', '-${Formatters.currency(_redeemedCredits + _redeemedLoyalty + _voucherAmount)}'),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.mintPastel,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Final Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                            Text(Formatters.currency(_finalTotal), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton(onPressed: _submitting ? null : () => _checkout('CASH'), child: const Text('Cash')),
                    ElevatedButton(onPressed: _submitting ? null : () => _checkout('UPI'), child: const Text('UPI')),
                    ElevatedButton(onPressed: _submitting ? null : () => _checkout('CARD'), child: const Text('Card')),
                    OutlinedButton(onPressed: _submitting ? null : () => _checkout('HOLD', isHold: true), child: const Text('Hold Bill')),
                    OutlinedButton(onPressed: _submitting ? null : () => _checkout('PAY_LATER'), child: const Text('Pay Later')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hopkid Mobile POS'),
        actions: [
          DropdownButton<String>(
            value: _orderType,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(value: 'WALK_IN', child: Text('Walk In')),
              DropdownMenuItem(value: 'ONLINE', child: Text('Online')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _orderType = v);
            },
          ),
          IconButton(
            onPressed: () => context.push('/pos/registers'),
            icon: const Icon(Remix.safe_2_line),
            tooltip: 'Sales Register',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barcode / Product Search + Customer Mobile
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: _searchVariants,
                  onSubmitted: _scanBarcode,
                  decoration: InputDecoration(
                    hintText: 'Scan barcode (Enter) or search product...',
                    prefixIcon: const Icon(Remix.barcode_line, color: AppColors.brandPrimary),
                    suffixIcon: IconButton(
                      icon: const Icon(Remix.search_line),
                      onPressed: () => _searchVariants(_searchCtrl.text),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _mobileCtrl,
                        keyboardType: TextInputType.phone,
                        onSubmitted: _lookupCustomer,
                        decoration: InputDecoration(
                          hintText: _customer != null ? '${_customer!['name']} (${_customer!['loyalty_points']} pts)' : 'Customer Mobile...',
                          prefixIcon: const Icon(Remix.user_smile_line),
                          suffixIcon: IconButton(
                            icon: const Icon(Remix.check_line),
                            onPressed: () => _lookupCustomer(_mobileCtrl.text),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_salesmen.isNotEmpty)
                      DropdownButton<int>(
                        value: _salesmanId,
                        items: _salesmen
                            .map((s) => DropdownMenuItem<int>(
                                  value: s['id'] as int,
                                  child: Text(s['name']?.toString() ?? '', style: const TextStyle(fontSize: 12)),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _salesmanId = v),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Product Variants List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: _variants.length,
                    itemBuilder: (_, idx) {
                      final v = _variants[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () => _addVariant(v),
                          title: Text(v['product_name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                          subtitle: Text('${v['item_code']} · Stock: ${v['stock_qty']}', style: const TextStyle(fontSize: 12)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(Formatters.currency(v['selling_price'] as num?), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(color: AppColors.brandPrimary, borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Remix.add_line, color: Colors.white, size: 18),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.surfacePrimary,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$_totalQty Items in Bill', style: const TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
                    Text(Formatters.currency(_finalTotal), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.brandSecondary)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _cart.isEmpty ? null : _openCartSheet,
                icon: const Icon(Remix.shopping_bag_3_fill, size: 18),
                label: const Text('Review & Pay'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.secondaryText)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
