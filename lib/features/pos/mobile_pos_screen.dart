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
    this.qty = 1,
    this.discountPercent = 0,
  });

  final int variantId;
  final String itemCode;
  final String productName;
  final double mrp;
  final double unitCost;
  final int stockQty;
  final double taxRate;
  int qty;
  double discountPercent;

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
  double _additionalCharges = 0;
  double _couponDiscount = 0;
  String _couponCode = '';
  double _voucherAmount = 0;
  String _voucherCode = '';
  double _redeemedCredits = 0;
  double _redeemedLoyalty = 0;
  String _refNo = '';
  Map<String, dynamic>? _loadedOnlineOrder;
  bool _updatingOnlineOrder = false;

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
    final val = (_rawNet + _additionalCharges - _flatDiscount - _couponDiscount - _redeemedCredits - _redeemedLoyalty - _voucherAmount);
    return (val < 0 ? 0 : val).roundToDouble();
  }

  void _clearBill() {
    setState(() {
      _cart.clear();
      _flatDiscount = 0;
      _additionalCharges = 0;
      _couponDiscount = 0;
      _couponCode = '';
      _voucherAmount = 0;
      _voucherCode = '';
      _redeemedCredits = 0;
      _redeemedLoyalty = 0;
      _refNo = '';
      _loadedOnlineOrder = null;
    });
  }

  Future<bool> _loadOnlineOrderIntoCart(int orderId, String orderNo) async {
    if (_cart.isNotEmpty && _loadedOnlineOrder?['id'] != orderId) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Replace Current Cart?'),
          content: Text('Current POS cart has ${_cart.length} item(s). Replace them with online order $orderNo?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Replace')),
          ],
        ),
      );
      if (confirm != true) return false;
    }

    final res = await ref.read(authProvider.notifier).repo.getRecordDetails('/pos/online-orders/$orderId/load');
    final order = Map<String, dynamic>.from((res['order'] as Map?) ?? {});
    final customer = Map<String, dynamic>.from((res['customer'] as Map?) ?? {});
    final paymentSummary = Map<String, dynamic>.from((res['paymentSummary'] as Map?) ?? {});
    final rawItems = List<Map<String, dynamic>>.from(
      (order['items'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
    );

    final loadedLines = rawItems.map((it) {
      final qty = (it['qty'] as num?)?.toInt() ?? 1;
      final unitPrice = (it['unit_price'] as num?)?.toDouble() ?? 0;
      final mrp = (it['mrp'] as num?)?.toDouble() ?? unitPrice;
      final discountAmt = (it['discount'] as num?)?.toDouble() ?? 0;
      final gross = unitPrice * qty;
      final discountPct = gross > 0 ? ((discountAmt / gross) * 100).clamp(0.0, 100.0) : 0.0;
      return _PosCartLine(
        variantId: (it['variant_id'] as num?)?.toInt() ?? 0,
        itemCode: (it['sku'] ?? it['item_code'] ?? '').toString(),
        productName: (it['product_name'] ?? 'Online Item').toString(),
        mrp: mrp,
        unitCost: unitPrice,
        stockQty: qty,
        taxRate: (it['tax_rate'] as num?)?.toDouble() ?? 0,
        qty: qty < 1 ? 1 : qty,
        discountPercent: discountPct,
      );
    }).toList();

    if (!mounted) return false;
    setState(() {
      _orderType = 'ONLINE';
      _refNo = (order['order_no'] ?? orderNo).toString();
      _customer = customer;
      _mobileCtrl.text = (customer['mobile'] ?? order['customer_mobile'] ?? '').toString();
      _cart
        ..clear()
        ..addAll(loadedLines);
      _additionalCharges = (order['shipping_charges'] as num?)?.toDouble() ?? 0;
      _flatDiscount = 0;
      _couponCode = (order['coupon_code'] ?? '').toString();
      _couponDiscount = (order['coupon_discount'] as num?)?.toDouble() ?? 0;
      _voucherCode = (order['voucher_code'] ?? '').toString();
      _voucherAmount = (order['voucher_amount'] as num?)?.toDouble() ?? 0;
      _redeemedCredits = 0;
      _redeemedLoyalty = 0;
      _loadedOnlineOrder = {
        'id': order['id'] ?? orderId,
        'order_no': _refNo,
        'order_status': (order['order_status'] ?? '').toString().toUpperCase(),
        ...paymentSummary,
      };
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Loaded online order $_refNo into POS')),
    );
    return true;
  }

  Future<void> _advanceLoadedOnlineOrder(String nextStatus) async {
    final loaded = _loadedOnlineOrder;
    if (loaded == null || _updatingOnlineOrder) return;
    setState(() => _updatingOnlineOrder = true);
    try {
      final auth = ref.read(authProvider);
      await ref.read(authProvider.notifier).repo.patchAction(
        '/pos/online-orders/${loaded['id']}/status',
        {'status': nextStatus, 'branchId': auth.activeBranchId},
      );
      if (!mounted) return;
      setState(() {
        _loadedOnlineOrder = {...loaded, 'order_status': nextStatus};
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order ${loaded['order_no']} updated to ${nextStatus.replaceAll('_', ' ')}')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _updatingOnlineOrder = false);
    }
  }

  void _openOnlineOrdersSheet() {
    final auth = ref.read(authProvider);
    final searchCtrl = TextEditingController();
    List<Map<String, dynamic>> orders = [];
    bool sheetLoading = true;
    String? sheetError;
    int? loadingOrderId;
    bool initialized = false;

    Future<void> fetchOrders(StateSetter setSheetState, String query) async {
      setSheetState(() {
        sheetLoading = true;
        sheetError = null;
      });
      try {
        final res = await ref.read(authProvider.notifier).repo.listRecords(
          '/pos/online-orders',
          extraQuery: {
            if (auth.activeBranchId != null) 'branchId': auth.activeBranchId.toString(),
            if (query.trim().isNotEmpty) 'search': query.trim(),
            'limit': '30',
          },
        );
        orders = List<Map<String, dynamic>>.from(
          (res['items'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)),
        );
      } catch (e) {
        sheetError = e.toString().replaceFirst('Exception: ', '');
      } finally {
        setSheetState(() => sheetLoading = false);
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          if (!initialized) {
            initialized = true;
            Future.microtask(() => fetchOrders(setSheetState, ''));
          }
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Online Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      IconButton(
                        icon: const Icon(Remix.refresh_line),
                        onPressed: () => fetchOrders(setSheetState, searchCtrl.text),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: searchCtrl,
                    onSubmitted: (v) => fetchOrders(setSheetState, v),
                    decoration: InputDecoration(
                      hintText: 'Search order no, customer, mobile...',
                      prefixIcon: const Icon(Remix.search_line),
                      suffixIcon: IconButton(
                        icon: const Icon(Remix.search_line),
                        onPressed: () => fetchOrders(setSheetState, searchCtrl.text),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (sheetError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(sheetError!, style: const TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  Expanded(
                    child: sheetLoading
                        ? const Center(child: CircularProgressIndicator())
                        : orders.isEmpty
                            ? const Center(child: Text('No online orders assigned to this branch.'))
                            : ListView.builder(
                                controller: scrollCtrl,
                                itemCount: orders.length,
                                itemBuilder: (_, i) {
                                  final ord = orders[i];
                                  final id = (ord['id'] as num?)?.toInt() ?? 0;
                                  final orderNo = (ord['order_no'] ?? '').toString();
                                  final status = (ord['order_status'] ?? '').toString().toUpperCase();
                                  final canLoad = status != 'CANCELLED' && status != 'REJECTED';
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(
                                        '$orderNo · ${ord['customer_name'] ?? ''}',
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                      ),
                                      subtitle: Text(
                                        '${ord['customer_mobile'] ?? '—'} · ${Formatters.currency(ord['grand_total'] as num?)} · ${status.replaceAll('_', ' ')}',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      trailing: canLoad
                                          ? IconButton(
                                              tooltip: 'Load Order into POS',
                                              icon: loadingOrderId == id
                                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                                  : const Icon(Remix.pencil_line, color: AppColors.brandPrimary),
                                              onPressed: loadingOrderId != null
                                                  ? null
                                                  : () async {
                                                      setSheetState(() {
                                                        loadingOrderId = id;
                                                        sheetError = null;
                                                      });
                                                      try {
                                                        final loaded = await _loadOnlineOrderIntoCart(id, orderNo);
                                                        if (loaded && ctx.mounted) Navigator.pop(ctx);
                                                      } catch (e) {
                                                        setSheetState(() {
                                                          sheetError = e.toString().replaceFirst('Exception: ', '');
                                                        });
                                                      } finally {
                                                        if (ctx.mounted) setSheetState(() => loadingOrderId = null);
                                                      }
                                                    },
                                            )
                                          : null,
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _checkout(String mode, {bool isHold = false, List<Map<String, dynamic>>? splitPayments}) async {
    if (_cart.isEmpty || _submitting) return;
    final loaded = _loadedOnlineOrder;
    final isOnlineMode = _orderType == 'ONLINE' || loaded != null;

    if (loaded != null && mode == 'ONLINE' && !isHold) {
      if (loaded['is_already_paid'] == true || ((loaded['due_amount'] as num?)?.toDouble() ?? 0) <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order ${loaded['order_no']} is already PAID.')),
        );
        return;
      }
      setState(() => _submitting = true);
      try {
        final auth = ref.read(authProvider);
        final due = ((loaded['due_amount'] as num?)?.toDouble() ?? 0);
        final orderId = (loaded['id'] as num?)?.toInt() ?? 0;
        final res = await ref.read(authProvider.notifier).repo.collectOnlineOrderPayment(
          orderId,
          paymentMode: 'ONLINE',
          amount: due,
          branchId: auth.activeBranchId,
          idempotencyKey: 'mob-pos-onl-$orderId-${(due * 100).round()}',
        );
        final summary = Map<String, dynamic>.from((res['paymentSummary'] as Map?) ?? {});
        if (!mounted) return;
        setState(() {
          _loadedOnlineOrder = {...loaded, ...summary};
        });
        Navigator.of(context).maybePop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment ${summary['payment_status'] ?? 'PAID'} for ${loaded['order_no']}')),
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
      return;
    }

    if (isOnlineMode && !isHold && mode != 'ONLINE') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Disabled in Online mode. Use Online Payment or Hold Bill.')),
      );
      return;
    }
    if (!isOnlineMode && mode == 'ONLINE') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Switch to Online mode to use Online Payment.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final auth = ref.read(authProvider);
      final res = await ref.read(authProvider.notifier).repo.postAction('/pos/checkout', {
        'branch_id': auth.activeBranchId ?? 1,
        'financial_year': auth.financialYear,
        'order_type': _orderType,
        'ref_no': _refNo,
        'customer_id': _customer?['id'],
        'salesman_id': _salesmanId,
        'status': isHold ? 'HOLD' : 'COMPLETED',
        'payment_mode': mode,
        'payments': ?splitPayments,
        'flat_discount': _flatDiscount,
        'additional_charges': _additionalCharges,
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
                    ElevatedButton(
                      onPressed: _submitting || (_orderType != 'ONLINE' && _loadedOnlineOrder == null)
                          ? null
                          : () => _checkout('ONLINE'),
                      child: const Text('Online Payment'),
                    ),
                    ElevatedButton(
                      onPressed: _submitting || _orderType == 'ONLINE' || _loadedOnlineOrder != null
                          ? null
                          : () => _checkout('CASH'),
                      child: const Text('Cash'),
                    ),
                    ElevatedButton(
                      onPressed: _submitting || _orderType == 'ONLINE' || _loadedOnlineOrder != null
                          ? null
                          : () => _checkout('UPI'),
                      child: const Text('UPI'),
                    ),
                    ElevatedButton(
                      onPressed: _submitting || _orderType == 'ONLINE' || _loadedOnlineOrder != null
                          ? null
                          : () => _checkout('CARD'),
                      child: const Text('Card'),
                    ),
                    OutlinedButton(onPressed: _submitting ? null : () => _checkout('HOLD', isHold: true), child: const Text('Hold Bill')),
                    OutlinedButton(
                      onPressed: _submitting || _orderType == 'ONLINE' || _loadedOnlineOrder != null
                          ? null
                          : () => _checkout('PAY_LATER'),
                      child: const Text('Pay Later'),
                    ),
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
            onPressed: _openOnlineOrdersSheet,
            icon: const Icon(Remix.shopping_bag_3_line),
            tooltip: 'Online Orders',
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
          if (_loadedOnlineOrder != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.mintPastel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.brandPrimary.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ONLINE ORDER: ${_loadedOnlineOrder!['order_no']}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.brandSecondary),
                        ),
                        Text(
                          '${(_loadedOnlineOrder!['order_status'] ?? '').toString().replaceAll('_', ' ')} · ${_loadedOnlineOrder!['payment_mode']} · ${_loadedOnlineOrder!['payment_status']}',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  if (_loadedOnlineOrder!['order_status'] == 'ASSIGNED_TO_STORE')
                    TextButton(
                      onPressed: _updatingOnlineOrder ? null : () => _advanceLoadedOnlineOrder('ACCEPTED_BY_STORE'),
                      child: const Text('Accept'),
                    )
                  else if (_loadedOnlineOrder!['order_status'] == 'ACCEPTED_BY_STORE')
                    TextButton(
                      onPressed: _updatingOnlineOrder ? null : () => _advanceLoadedOnlineOrder('PREPARING'),
                      child: const Text('Preparing'),
                    )
                  else if (_loadedOnlineOrder!['order_status'] == 'PREPARING')
                    TextButton(
                      onPressed: _updatingOnlineOrder ? null : () => _advanceLoadedOnlineOrder('PACKED'),
                      child: const Text('Packed'),
                    )
                  else if (_loadedOnlineOrder!['order_status'] == 'PACKED')
                    TextButton(
                      onPressed: _updatingOnlineOrder ? null : () => _advanceLoadedOnlineOrder('READY_FOR_DISPATCH'),
                      child: const Text('Ready'),
                    ),
                  IconButton(
                    icon: const Icon(Remix.close_line, size: 18),
                    tooltip: 'Detach online order',
                    onPressed: _clearBill,
                  ),
                ],
              ),
            ),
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
