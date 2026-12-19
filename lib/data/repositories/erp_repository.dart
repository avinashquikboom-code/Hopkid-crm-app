import '../../core/storage/secure_storage_service.dart';

/// Standalone in-memory repository for Hopkid CRM mobile app (no network/API calls).
class ErpRepository {
  ErpRepository({void Function()? onUnauthorized});

  static const List<String> _allModules = [
    'dashboard', 'masters', 'inventory', 'contacts', 'purchase', 'stock_transfer',
    'pos', 'sales', 'payments', 'reports', 'crm', 'gift_cards', 'utilities',
    'user_management', 'settings', 'webhooks', 'ecommerce', 'manage',
  ];

  static final Map<String, Map<String, bool>> _fullPerms = {
    for (final m in _allModules)
      m: {'canView': true, 'canCreate': true, 'canEdit': true, 'canDelete': true},
  };

  final List<Map<String, dynamic>> _branches = [
    {'id': 1, 'code': 'HK-MUM-01', 'name': 'Hopkid Flagship - Bandra', 'type': 'Retail Store', 'city': 'Mumbai', 'phone': '022-26401122', 'gstin': '27AABCH1234F1Z5', 'active': 1},
    {'id': 2, 'code': 'HK-WH-01', 'name': 'Hopkid Central Warehouse', 'type': 'Warehouse', 'city': 'Thane', 'phone': '022-28903344', 'gstin': '27AABCH1234F1Z5', 'active': 1},
    {'id': 3, 'code': 'HK-PUN-01', 'name': 'Hopkid Store - Koregaon Park', 'type': 'Retail Store', 'city': 'Pune', 'phone': '020-26152233', 'gstin': '27AABCH1234F1Z5', 'active': 1},
  ];

  final Map<String, List<Map<String, dynamic>>> _collections = {
    '/masters/employees': [
      {'id': 1, 'code': 'EMP-001', 'name': 'Aarav Sharma', 'phone': '9820112233', 'designation': 'Senior Salesman', 'commission_rate': 2.5, 'salary': 28000, 'active': 1},
      {'id': 2, 'code': 'EMP-002', 'name': 'Meera Joshi', 'phone': '9820445566', 'designation': 'Fashion Advisor', 'commission_rate': 2.0, 'salary': 24000, 'active': 1},
    ],
    '/masters/tax-groups': [
      {'id': 1, 'name': 'GST 5%', 'rate': 5, 'cgst': 2.5, 'sgst': 2.5, 'igst': 5, 'description': 'Apparel below ₹1000', 'active': 1},
      {'id': 2, 'name': 'GST 12%', 'rate': 12, 'cgst': 6, 'sgst': 6, 'igst': 12, 'description': 'Apparel ₹1000 and above', 'active': 1},
    ],
    '/masters/coupons': [
      {'id': 1, 'code': 'HOPKID10', 'name': 'Welcome 10% Off', 'discount_type': 'PERCENT', 'discount_value': 10, 'min_bill_amount': 999, 'active': 1},
      {'id': 2, 'code': 'FESTIVE200', 'name': 'Festive Flat ₹200', 'discount_type': 'FLAT', 'discount_value': 200, 'min_bill_amount': 1499, 'active': 1},
    ],
    '/masters/loyalty-rules': [
      {'id': 1, 'name': 'Hopkid Family Club', 'tier_name': 'Gold', 'points_per_100': 2, 'redeem_value_per_point': 1, 'active': 1},
    ],
    '/masters/expense-types': [
      {'id': 1, 'name': 'Store Rent', 'category': 'Fixed', 'description': 'Monthly retail store rent', 'active': 1},
      {'id': 2, 'name': 'Electricity & Utilities', 'category': 'Operational', 'description': 'Power & internet', 'active': 1},
    ],
    '/masters/additional-charges': [
      {'id': 1, 'name': 'Gift Wrapping', 'charge_type': 'FIXED', 'amount': 49, 'active': 1},
      {'id': 2, 'name': 'Alteration Charge', 'charge_type': 'FIXED', 'amount': 99, 'active': 1},
    ],
    '/masters/banks': [
      {'id': 1, 'name': 'HDFC Bank', 'account_name': 'Hopkid Retail Pvt Ltd', 'account_number': '50200044881122', 'ifsc': 'HDFC0000145', 'upi_id': 'hopkid@hdfcbank', 'current_balance': 524800, 'active': 1},
      {'id': 2, 'name': 'ICICI Bank', 'account_name': 'Hopkid Retail Pvt Ltd', 'account_number': '000405112299', 'ifsc': 'ICIC0000004', 'upi_id': 'hopkid@icici', 'current_balance': 289400, 'active': 1},
    ],
    '/masters/brands': [
      {'id': 1, 'name': 'Hopkid Originals', 'code': 'HK-ORG', 'description': 'In-house kids fashion label', 'active': 1},
      {'id': 2, 'name': 'Little Cub', 'code': 'LCB', 'description': 'Toddler & baby wear', 'active': 1},
      {'id': 3, 'name': 'Starry Kids', 'code': 'STR', 'description': 'Party & festive wear', 'active': 1},
    ],
    '/masters/departments': [
      {'id': 1, 'name': 'Boys', 'code': 'BOY', 'description': 'Boys apparel 2-14Y', 'active': 1},
      {'id': 2, 'name': 'Girls', 'code': 'GRL', 'description': 'Girls apparel 2-14Y', 'active': 1},
      {'id': 3, 'name': 'Infant & Baby', 'code': 'INF', 'description': '0-24 Months', 'active': 1},
    ],
    '/masters/colors': [
      {'id': 1, 'name': 'Hopkid Mint', 'hex_code': '#3BA38B', 'code': 'MNT', 'active': 1},
      {'id': 2, 'name': 'Berry Pink', 'hex_code': '#A7144C', 'code': 'BRY', 'active': 1},
      {'id': 3, 'name': 'Sunny Yellow', 'hex_code': '#FABF14', 'code': 'SNY', 'active': 1},
    ],
    '/masters/sizes': [
      {'id': 1, 'name': '2-3Y', 'code': '2-3Y', 'sort_order': 1, 'active': 1},
      {'id': 2, 'name': '4-5Y', 'code': '4-5Y', 'sort_order': 2, 'active': 1},
      {'id': 3, 'name': '6-7Y', 'code': '6-7Y', 'sort_order': 3, 'active': 1},
    ],
    '/masters/size-groups': [
      {'id': 1, 'name': 'Kids Standard (2Y-10Y)', 'description': 'Age-based sizes', 'active': 1},
      {'id': 2, 'name': 'Infant (0-24M)', 'description': 'Month-based sizes', 'active': 1},
    ],
    '/masters/categories': [
      {'id': 1, 'name': 'T-Shirts & Tops', 'code': 'TEE', 'description': 'Casual tees', 'active': 1},
      {'id': 2, 'name': 'Dresses & Frocks', 'code': 'DRS', 'description': 'Party dresses', 'active': 1},
      {'id': 3, 'name': 'Festive & Ethnic', 'code': 'ETH', 'description': 'Kurtas & lehengas', 'active': 1},
    ],
    '/masters/sub-categories': [
      {'id': 1, 'name': 'Graphic Tees', 'code': 'GTEE', 'commission_percent': 3.0, 'active': 1},
      {'id': 2, 'name': 'Party Frocks', 'code': 'PFRK', 'commission_percent': 4.0, 'active': 1},
    ],
    '/inventory/products': [
      {'id': 1, 'name': 'Dino Explorer Cotton Tee', 'sku': 'HK-TEE-101', 'barcode': '890100100101', 'brand_name': 'Hopkid Originals', 'mrp': 699, 'selling_price': 599, 'total_stock': 70, 'active': 1},
      {'id': 2, 'name': 'Berry Blossom Party Dress', 'sku': 'HK-DRS-201', 'barcode': '890100100201', 'brand_name': 'Starry Kids', 'mrp': 1499, 'selling_price': 1299, 'total_stock': 32, 'active': 1},
      {'id': 3, 'name': 'Sunny Festive Kurta Pajama', 'sku': 'HK-ETH-301', 'barcode': '890100100301', 'brand_name': 'Starry Kids', 'mrp': 1799, 'selling_price': 1599, 'total_stock': 22, 'active': 1},
      {'id': 4, 'name': 'Little Cub Mint Romper', 'sku': 'HK-RMP-401', 'barcode': '890100100401', 'brand_name': 'Little Cub', 'mrp': 599, 'selling_price': 499, 'total_stock': 35, 'active': 1},
    ],
    '/inventory/variants/search': [
      {'id': 1, 'product_id': 1, 'product_name': 'Dino Explorer Cotton Tee', 'item_code': 'HK-TEE-101-MNT-45', 'barcode': '8901001001011', 'color_name': 'Hopkid Mint', 'size_name': '4-5Y', 'mrp': 699, 'selling_price': 599, 'stock_qty': 42, 'tax_rate': 5, 'commission_percent': 3.0},
      {'id': 2, 'product_id': 1, 'product_name': 'Dino Explorer Cotton Tee', 'item_code': 'HK-TEE-101-NVY-67', 'barcode': '8901001001012', 'color_name': 'Classic Navy', 'size_name': '6-7Y', 'mrp': 699, 'selling_price': 599, 'stock_qty': 28, 'tax_rate': 5, 'commission_percent': 3.0},
      {'id': 3, 'product_id': 2, 'product_name': 'Berry Blossom Party Dress', 'item_code': 'HK-DRS-201-BRY-45', 'barcode': '8901001002011', 'color_name': 'Berry Pink', 'size_name': '4-5Y', 'mrp': 1499, 'selling_price': 1299, 'stock_qty': 18, 'tax_rate': 12, 'commission_percent': 4.0},
      {'id': 4, 'product_id': 3, 'product_name': 'Sunny Festive Kurta Pajama', 'item_code': 'HK-ETH-301-SNY-67', 'barcode': '8901001003011', 'color_name': 'Sunny Yellow', 'size_name': '6-7Y', 'mrp': 1799, 'selling_price': 1599, 'stock_qty': 22, 'tax_rate': 12, 'commission_percent': 3.5},
      {'id': 5, 'product_id': 4, 'product_name': 'Little Cub Mint Romper', 'item_code': 'HK-RMP-401-MNT-23', 'barcode': '8901001004011', 'color_name': 'Hopkid Mint', 'size_name': '2-3Y', 'mrp': 599, 'selling_price': 499, 'stock_qty': 35, 'tax_rate': 5, 'commission_percent': 2.5},
    ],
    '/inventory/stock-verifications': [],
    '/inventory/not-found-register': [],
    '/contacts/customers': [
      {'id': 1, 'name': 'Sneha Kapoor', 'mobile': '9820554433', 'email': 'sneha.kapoor@gmail.com', 'city': 'Mumbai', 'membership_tier': 'Gold', 'loyalty_points': 240, 'credit_balance': 350, 'due_payment': 0, 'total_purchase': 14850, 'active': 1},
      {'id': 2, 'name': 'Vikram Mehta', 'mobile': '9811223344', 'email': 'vikram.mehta@yahoo.com', 'city': 'Mumbai', 'membership_tier': 'Platinum', 'loyalty_points': 480, 'credit_balance': 500, 'due_payment': 1200, 'total_purchase': 28400, 'active': 1},
    ],
    '/contacts/suppliers': [
      {'id': 1, 'name': 'Rajesh Textiles', 'company_name': 'Rajesh Kids Apparel Pvt Ltd', 'phone': '9819001122', 'payable_balance': 24500, 'total_purchased': 148000, 'active': 1},
      {'id': 2, 'name': 'Surat Looms', 'company_name': 'Surat Looms & Fabrics', 'phone': '9825003344', 'payable_balance': 12000, 'total_purchased': 86000, 'active': 1},
    ],
    '/purchases': [
      {'id': 1, 'bill_no': 'PUR-2026-0001', 'supplier_name': 'Rajesh Textiles', 'purchase_date': '2026-12-01', 'total_amount': 43740, 'paid_amount': 30000, 'due_amount': 13740, 'payment_status': 'PARTIAL'},
    ],
    '/purchases/returns': [],
    '/stock-transfer/transfers': [],
    '/stock-transfer/requests': [
      {'id': 1, 'request_no': 'SRQ-2026-0001', 'source_branch_name': 'Hopkid Central Warehouse', 'dest_branch_name': 'Hopkid Flagship - Bandra', 'total_qty': 15, 'status': 'PENDING'},
    ],
    '/invoices': [
      {'id': 1, 'invoice_no': 'INV-2026-0001', 'invoice_date': '2026-12-08', 'customer_id': 1, 'customer_name': 'Sneha Kapoor', 'payment_mode': 'UPI', 'total_amount': 2598, 'paid_amount': 2598, 'due_amount': 0, 'payment_status': 'PAID', 'items': [{'product_name': 'Berry Blossom Party Dress', 'qty': 2, 'net_amount': 2598}]},
      {'id': 2, 'invoice_no': 'INV-2026-0002', 'invoice_date': '2026-12-09', 'customer_id': 2, 'customer_name': 'Vikram Mehta', 'payment_mode': 'CARD', 'total_amount': 3198, 'paid_amount': 1998, 'due_amount': 1200, 'payment_status': 'PARTIAL', 'items': [{'product_name': 'Sunny Festive Kurta Pajama', 'qty': 2, 'net_amount': 3198}]},
    ],
    '/pos/registers': [
      {'id': 1, 'register_no': 'REG-2026-001', 'branch_name': 'Hopkid Flagship - Bandra', 'cash_sales': 1098, 'upi_sales': 2598, 'card_sales': 3198, 'expected_cash': 6098, 'status': 'OPEN'},
    ],
    '/pos/exchanges': [],
    '/payments': [
      {'id': 1, 'txn_no': 'PAY-2026-0001', 'txn_type': 'PAYMENT_RECEIVED', 'party_name': 'Sneha Kapoor', 'txn_date': '2026-12-08', 'payment_mode': 'UPI', 'amount': 2598},
    ],
    '/expenses': [
      {'id': 1, 'expense_no': 'EXP-2026-0001', 'expense_type_name': 'Store Rent', 'vendor_name': 'Bandra Properties', 'expense_date': '2026-12-05', 'amount': 45000},
      {'id': 2, 'expense_no': 'EXP-2026-0002', 'expense_type_name': 'Electricity & Utilities', 'vendor_name': 'Adani Electricity', 'expense_date': '2026-12-07', 'amount': 4850},
    ],
    '/inventory/crm-discounts': [
      {'id': 1, 'name': 'Weekend Kids Special', 'code': 'WKND15', 'discount_type': 'PERCENT', 'value': 15, 'active': 1},
    ],
    '/vouchers': [
      {'id': 1, 'code': 'HKGIFT500', 'title': 'Birthday Gift ₹500', 'initial_value': 500, 'balance_value': 500, 'expiry_date': '2027-06-30', 'status': 'ACTIVE'},
    ],
    '/voucher-styles': [
      {'id': 1, 'name': 'Hopkid Celebration Mint', 'template_code': 'CELEBRATION_MINT', 'header_text': 'Happy Celebration from Hopkid!', 'active': 1},
    ],
    '/users': [
      {'id': 1, 'username': 'admin', 'name': 'Ananya Verma', 'email': 'ananya@hopkid.in', 'role_name': 'Super Admin', 'active': 1},
      {'id': 2, 'username': 'manager', 'name': 'Rohan Kulkarni', 'email': 'rohan@hopkid.in', 'role_name': 'Store Manager', 'active': 1},
      {'id': 3, 'username': 'cashier', 'name': 'Priya Nair', 'email': 'priya@hopkid.in', 'role_name': 'POS Cashier', 'active': 1},
    ],
    '/roles': [
      {'id': 1, 'name': 'Super Admin', 'description': 'Full ERP, POS & System Access', 'permissions': _allModules},
      {'id': 2, 'name': 'Store Manager', 'description': 'Store Operations & Inventory', 'permissions': _allModules},
      {'id': 3, 'name': 'POS Cashier', 'description': 'POS Billing & Customers', 'permissions': ['dashboard', 'pos', 'sales', 'contacts']},
    ],
    '/webhooks': [
      {'id': 1, 'name': 'HRM Sales Sync Webhook', 'event_type': 'invoice.created', 'http_method': 'POST', 'callback_url': 'https://hopkid.3dweb.in/api/webhooks/hopkid', 'active': 1},
    ],
    '/ecommerce/orders': [
      {'id': 1, 'order_no': 'HK-ECOM-9001', 'customer_name': 'Riya Sen', 'order_date': '2026-12-10', 'total_amount': 1898, 'fulfillment_status': 'PACKED'},
    ],
  };

  final Map<String, Map<String, dynamic>> _settings = {
    'whatsapp_config': {'enabled': true, 'provider': 'Meta Cloud API', 'senderName': 'Hopkid Retail'},
    'email_config': {'enabled': true, 'smtpHost': 'smtp.hopkid.in', 'fromEmail': 'noreply@hopkid.in'},
    'pos_settings': {'allowNegativeStock': false, 'roundOffEnabled': true, 'loyaltyEarnEnabled': true},
    'integrations': {'ecomSyncEnabled': true, 'hrmCommissionSync': true},
    'report_scheduler': {'dailySalesEmail': true, 'scheduleTime': '22:00'},
  };

  Map<String, dynamic> get _mockUser => {
        'id': 1,
        'username': 'admin',
        'name': 'Ananya Verma',
        'email': 'ananya@hopkid.in',
        'roleId': 1,
        'roleName': 'Super Admin',
        'branchId': 1,
        'permissions': _fullPerms,
      };

  Future<Map<String, dynamic>> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      throw Exception('Username and password are required');
    }
    const token = 'hopkid_offline_local_token';
    await SecureStorageService.saveToken(token);
    return {'token': token, 'user': _mockUser, 'branches': _branches};
  }

  Future<Map<String, dynamic>> fetchMe() async {
    return {'user': _mockUser, 'branches': _branches};
  }

  Future<void> logout() async {
    await SecureStorageService.clearToken();
  }

  Future<Map<String, dynamic>> getDashboardSummary({
    required String financialYear,
    int? branchId,
  }) async {
    final invoices = _collections['/invoices']!;
    final totalSales = invoices.fold<num>(0, (s, i) => s + ((i['total_amount'] as num?) ?? 0));
    final dueTotal = invoices.fold<num>(0, (s, i) => s + ((i['due_amount'] as num?) ?? 0));
    final variants = _collections['/inventory/variants/search']!;
    final stockQty = variants.fold<int>(0, (s, v) => s + ((v['stock_qty'] as num?)?.toInt() ?? 0));
    final expenses = _collections['/expenses']!.fold<num>(0, (s, e) => s + ((e['amount'] as num?) ?? 0));
    final bankBal = _collections['/masters/banks']!.fold<num>(0, (s, b) => s + ((b['current_balance'] as num?) ?? 0));

    final kpis = [
      {'key': 'sales', 'label': 'Sales', 'value': totalSales, 'format': 'currency', 'route': '/sales/invoices'},
      {'key': 'invoices', 'label': 'Invoices', 'value': invoices.length, 'format': 'number', 'route': '/sales/invoices'},
      {'key': 'soldQuantity', 'label': 'Sold Quantity', 'value': 4, 'format': 'number', 'route': '/reports'},
      {'key': 'customers', 'label': 'Customers', 'value': _collections['/contacts/customers']!.length, 'format': 'number', 'route': '/contacts/customers'},
      {'key': 'toReceive', 'label': 'To Receive', 'value': dueTotal, 'format': 'currency', 'route': '/payments/payment-received'},
      {'key': 'salesReturn', 'label': 'Sales Return', 'value': 0, 'format': 'currency', 'route': '/pos/exchanges'},
      {'key': 'purchase', 'label': 'Purchase', 'value': 43740, 'format': 'currency', 'route': '/purchase/list'},
      {'key': 'purchaseBills', 'label': 'Purchase Bills', 'value': _collections['/purchases']!.length, 'format': 'number', 'route': '/purchase/list'},
      {'key': 'purchaseQuantity', 'label': 'Purchase Quantity', 'value': 50, 'format': 'number', 'route': '/purchase/list'},
      {'key': 'suppliers', 'label': 'Suppliers', 'value': _collections['/contacts/suppliers']!.length, 'format': 'number', 'route': '/contacts/suppliers'},
      {'key': 'toPay', 'label': 'To Pay', 'value': 13740, 'format': 'currency', 'route': '/purchase/list'},
      {'key': 'purchaseReturn', 'label': 'Purchase Return', 'value': 0, 'format': 'currency', 'route': '/purchase/returns'},
      {'key': 'paid', 'label': 'Paid', 'value': 30000, 'format': 'currency', 'route': '/payments/take-money-out'},
      {'key': 'expense', 'label': 'Expense', 'value': expenses, 'format': 'currency', 'route': '/payments/expenses'},
      {'key': 'products', 'label': 'Products', 'value': _collections['/inventory/products']!.length, 'format': 'number', 'route': '/inventory/products'},
      {'key': 'stockQuantity', 'label': 'Stock Quantity', 'value': stockQty, 'format': 'number', 'route': '/inventory/products'},
      {'key': 'stockValue', 'label': 'Stock Value', 'value': 62400, 'format': 'currency', 'route': '/inventory/products'},
      {'key': 'cashInHand', 'label': 'Cash in Hand', 'value': 6098, 'format': 'currency', 'route': '/pos/sales-register'},
      {'key': 'grossProfit', 'label': 'Gross Profit', 'value': (totalSales * 0.42).round(), 'format': 'currency', 'route': '/reports'},
      {'key': 'avgProfitMargin', 'label': 'Average Profit Margin', 'value': 42.0, 'format': 'percent', 'route': '/reports'},
      {'key': 'avgCartValue', 'label': 'Average Cart Value', 'value': invoices.isNotEmpty ? totalSales / invoices.length : 0, 'format': 'currency', 'route': '/sales/invoices'},
      {'key': 'avgBills', 'label': 'Average Bills', 'value': invoices.length, 'format': 'number', 'route': '/sales/invoices'},
      {'key': 'bankAccounts', 'label': 'Bank Accounts', 'value': bankBal, 'format': 'currency', 'route': '/masters/banks'},
      {'key': 'onlineOrders', 'label': 'Online Orders', 'value': _collections['/ecommerce/orders']!.length, 'format': 'number', 'route': '/ecommerce/orders'},
    ];
    final salesTrend = [
      {'label': 'Dec 06', 'sales': 1850},
      {'label': 'Dec 07', 'sales': 2490},
      {'label': 'Dec 08', 'sales': 2598},
      {'label': 'Dec 09', 'sales': 3198},
      {'label': 'Dec 10', 'sales': 2150},
      {'label': 'Dec 11', 'sales': 3890},
      {'label': 'Today', 'sales': totalSales},
    ];
    final paymentBreakdown = [
      {'mode': 'UPI', 'amount': 4850, 'color': 0xFF3BA38B},
      {'mode': 'CARD', 'amount': 3198, 'color': 0xFF057A70},
      {'mode': 'CASH', 'amount': 1940, 'color': 0xFFFABF14},
      {'mode': 'CREDIT', 'amount': 1200, 'color': 0xFFA7144C},
    ];
    return {
      'kpis': kpis,
      'recentInvoices': invoices,
      'salesTrend': salesTrend,
      'paymentBreakdown': paymentBreakdown,
    };
  }

  Future<Map<String, dynamic>> listRecords(
    String endpoint, {
    String? search,
    String? active,
    int page = 1,
    int pageSize = 20,
    Map<String, dynamic>? extraQuery,
  }) async {
    if (endpoint == '/reports/run') {
      final rows = _collections['/invoices']!
          .map((i) => {
                'invoice_no': i['invoice_no'],
                'date': i['invoice_date'],
                'customer': i['customer_name'],
                'mode': i['payment_mode'],
                'net_sales': i['total_amount'],
              })
          .toList();
      return {'rows': rows};
    }

    var list = endpoint == '/masters/branches'
        ? _branches
        : (_collections[endpoint] ?? <Map<String, dynamic>>[]);

    if (endpoint == '/inventory/variants/search' && extraQuery?['q'] != null) {
      final q = extraQuery!['q'].toString().trim().toLowerCase();
      if (q.isNotEmpty) {
        list = list.where((x) => x.toString().toLowerCase().contains(q)).toList();
      }
    }
    if (endpoint == '/payments' && extraQuery?['txnType'] != null) {
      list = list.where((x) => x['txn_type'] == extraQuery!['txnType']).toList();
    }
    if (endpoint == '/stock-transfer/requests' && extraQuery?['status'] != null) {
      list = list.where((x) => x['status'] == extraQuery!['status']).toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      list = list.where((x) => x.toString().toLowerCase().contains(q)).toList();
    }
    if (active != null && active.isNotEmpty) {
      list = list.where((x) => '${x['active']}' == active).toList();
    }
    return {'items': list, 'total': list.length, 'page': 1, 'totalPages': 1};
  }

  Future<Map<String, dynamic>> createRecord(String endpoint, Map<String, dynamic> body) async {
    final list = endpoint == '/masters/branches' ? _branches : (_collections[endpoint] ??= []);
    final nextId = list.fold<int>(0, (m, x) => (x['id'] as int? ?? 0) > m ? (x['id'] as int) : m) + 1;
    final item = {'id': nextId, 'active': 1, ...body};
    list.insert(0, item);
    return {'item': item};
  }

  Future<Map<String, dynamic>> updateRecord(String endpoint, int id, Map<String, dynamic> body) async {
    final list = endpoint == '/masters/branches' ? _branches : (_collections[endpoint] ?? []);
    final idx = list.indexWhere((x) => x['id'] == id);
    if (idx >= 0) {
      list[idx] = {...list[idx], ...body};
      return {'item': list[idx]};
    }
    return {'item': body};
  }

  Future<void> toggleStatus(String endpoint, int id, int nextActive) async {
    final list = endpoint == '/masters/branches' ? _branches : (_collections[endpoint] ?? []);
    final idx = list.indexWhere((x) => x['id'] == id);
    if (idx >= 0) list[idx]['active'] = nextActive;
  }

  Future<void> deleteRecord(String endpoint, int id) async {
    final list = endpoint == '/masters/branches' ? _branches : (_collections[endpoint] ?? []);
    list.removeWhere((x) => x['id'] == id);
  }

  Future<Map<String, dynamic>> getRecordDetails(String endpoint) async {
    if (endpoint == '/pos/context') {
      return {'salesmen': _collections['/masters/employees'], 'branches': _branches};
    }
    if (endpoint == '/settings') {
      return {'settings': _settings};
    }
    if (endpoint.startsWith('/inventory/variants/barcode/')) {
      final code = endpoint.split('/').last;
      final item = _collections['/inventory/variants/search']!.firstWhere(
        (v) => v['barcode'] == code || v['item_code'] == code,
        orElse: () => throw Exception('No product found for barcode $code'),
      );
      return {'item': item};
    }
    if (endpoint.startsWith('/contacts/customers/by-mobile/')) {
      final mobile = endpoint.split('/').last;
      final item = _collections['/contacts/customers']!.firstWhere(
        (c) => c['mobile'] == mobile,
        orElse: () => throw Exception('Customer not found'),
      );
      return {'item': item};
    }
    if (endpoint.startsWith('/inventory/products/')) {
      final id = int.tryParse(endpoint.split('/').last) ?? 1;
      final p = _collections['/inventory/products']!.firstWhere((x) => x['id'] == id, orElse: () => _collections['/inventory/products']!.first);
      final vars = _collections['/inventory/variants/search']!.where((v) => v['product_id'] == id).toList();
      return {'item': p, 'variants': vars};
    }
    if (endpoint.startsWith('/contacts/customers/') && endpoint.endsWith('/history')) {
      final id = int.tryParse(endpoint.split('/')[3]) ?? 1;
      final c = _collections['/contacts/customers']!.firstWhere((x) => x['id'] == id);
      final invs = _collections['/invoices']!.where((i) => i['customer_id'] == id).toList();
      return {'item': c, 'invoices': invs};
    }
    if (endpoint.startsWith('/invoices/')) {
      final id = int.tryParse(endpoint.split('/').last) ?? 1;
      final inv = _collections['/invoices']!.firstWhere((x) => x['id'] == id, orElse: () => _collections['/invoices']!.first);
      return {'item': inv, 'items': inv['items'] ?? []};
    }
    return {};
  }

  Future<Map<String, dynamic>> postAction(String endpoint, Map<String, dynamic> body) async {
    if (endpoint == '/pos/checkout') {
      final items = List<Map<String, dynamic>>.from(body['items'] ?? []);
      final total = items.fold<num>(0, (s, i) => s + ((i['qty'] as num) * (i['unit_cost'] as num)));
      final isHold = body['status'] == 'HOLD';
      final invNo = '${isHold ? 'HLD' : 'INV-2026'}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
      final inv = {
        'id': DateTime.now().millisecondsSinceEpoch,
        'invoice_no': invNo,
        'invoice_date': DateTime.now().toIso8601String().substring(0, 10),
        'customer_id': body['customer_id'],
        'customer_name': 'Walk-in Customer',
        'payment_mode': body['payment_mode'] ?? 'CASH',
        'total_amount': total,
        'paid_amount': isHold ? 0 : total,
        'due_amount': 0,
        'payment_status': isHold ? 'HOLD' : 'PAID',
        'items': items,
      };
      if (!isHold) {
        _collections['/invoices']!.insert(0, inv);
      }
      return {'invoice': inv};
    }
    if (endpoint.endsWith('/decision')) {
      final id = int.tryParse(endpoint.split('/')[3]);
      final reqs = _collections['/stock-transfer/requests']!;
      final idx = reqs.indexWhere((r) => r['id'] == id);
      if (idx >= 0) reqs[idx]['status'] = body['decision'];
      return {'ok': true};
    }
    if (endpoint.endsWith('/receive-payment')) {
      final id = int.tryParse(endpoint.split('/')[2]);
      final invs = _collections['/invoices']!;
      final idx = invs.indexWhere((i) => i['id'] == id);
      if (idx >= 0) {
        invs[idx]['due_amount'] = 0;
        invs[idx]['payment_status'] = 'PAID';
      }
      return {'ok': true};
    }
    if (endpoint.endsWith('/test')) {
      return {
        'log': {'status': 'SUCCESS', 'response_status': 200}
      };
    }
    return {'ok': true};
  }

  Future<Map<String, dynamic>> patchAction(String endpoint, Map<String, dynamic> body) async => {'ok': true};

  Future<Map<String, dynamic>> putAction(String endpoint, Map<String, dynamic> body) async {
    if (endpoint.startsWith('/settings/')) {
      final key = endpoint.split('/').last;
      _settings[key] = Map<String, dynamic>.from(body['value'] ?? {});
    }
    return {'ok': true};
  }
}
