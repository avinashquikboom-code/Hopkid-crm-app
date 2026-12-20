import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

class ErpModuleGroup {
  const ErpModuleGroup({
    required this.title,
    required this.moduleKey,
    required this.icon,
    required this.items,
  });

  final String title;
  final String moduleKey;
  final IconData icon;
  final List<({String label, String route})> items;
}

const List<ErpModuleGroup> erpModuleGroups = [
  ErpModuleGroup(
    title: 'Masters',
    moduleKey: 'masters',
    icon: Remix.database_2_line,
    items: [
      (label: 'Branch', route: '/crud/branches'),
      (label: 'Employee', route: '/crud/employees'),
      (label: 'Tax Group', route: '/crud/tax-groups'),
      (label: 'Coupon', route: '/crud/coupons'),
      (label: 'Loyalty Point', route: '/crud/loyalty-rules'),
      (label: 'Expense Type', route: '/crud/expense-types'),
      (label: 'Additional Charges', route: '/crud/additional-charges'),
      (label: 'Banks', route: '/crud/banks'),
    ],
  ),
  ErpModuleGroup(
    title: 'Inventory',
    moduleKey: 'inventory',
    icon: Remix.store_2_line,
    items: [
      (label: 'Product', route: '/inventory/products'),
      (label: 'Brand', route: '/crud/brands'),
      (label: 'Department', route: '/crud/departments'),
      (label: 'Color', route: '/crud/colors'),
      (label: 'Size', route: '/crud/sizes'),
      (label: 'Size Group', route: '/crud/size-groups'),
      (label: 'Category', route: '/crud/categories'),
      (label: 'Sub Category', route: '/crud/sub-categories'),
      (label: 'Stock Verification', route: '/inventory/stock-verification'),
      (label: 'Not Found Register', route: '/crud/not-found-register'),
    ],
  ),
  ErpModuleGroup(
    title: 'Contacts',
    moduleKey: 'contacts',
    icon: Remix.contacts_book_2_line,
    items: [
      (label: 'Customers', route: '/contacts/customers'),
      (label: 'Suppliers', route: '/contacts/suppliers'),
    ],
  ),
  ErpModuleGroup(
    title: 'Purchase',
    moduleKey: 'purchase',
    icon: Remix.shopping_bag_3_line,
    items: [
      (label: 'Purchase List', route: '/purchase/list'),
      (label: 'Purchase Return List', route: '/purchase/returns'),
    ],
  ),
  ErpModuleGroup(
    title: 'Stock Transfer',
    moduleKey: 'stock_transfer',
    icon: Remix.truck_line,
    items: [
      (label: 'Stock Transfer List', route: '/stock-transfer/list'),
      (label: 'Stock Request List', route: '/stock-transfer/requests'),
      (label: 'Stock Request Approval', route: '/stock-transfer/approvals'),
    ],
  ),
  ErpModuleGroup(
    title: 'Sales & POS',
    moduleKey: 'sales',
    icon: Remix.file_list_3_line,
    items: [
      (label: 'Mobile POS Billing', route: '/pos'),
      (label: 'Invoices', route: '/sales/invoices'),
      (label: 'Sales Register', route: '/pos/registers'),
      (label: 'Sales Exchanges', route: '/pos/exchanges'),
    ],
  ),
  ErpModuleGroup(
    title: 'Payments',
    moduleKey: 'payments',
    icon: Remix.wallet_3_line,
    items: [
      (label: 'Add Money', route: '/payments/ADD_MONEY'),
      (label: 'Take Money Out', route: '/payments/TAKE_MONEY_OUT'),
      (label: 'Advance Payment', route: '/payments/ADVANCE_PAYMENT'),
      (label: 'Payment Received', route: '/payments/PAYMENT_RECEIVED'),
      (label: 'Opening Balance', route: '/payments/OPENING_BALANCE'),
      (label: 'Expenses', route: '/payments/expenses'),
    ],
  ),
  ErpModuleGroup(
    title: 'Reports',
    moduleKey: 'reports',
    icon: Remix.bar_chart_box_line,
    items: [
      (label: 'Reports Center', route: '/reports'),
    ],
  ),
  ErpModuleGroup(
    title: 'CRM',
    moduleKey: 'crm',
    icon: Remix.customer_service_2_line,
    items: [
      (label: 'Variant Stock Levels', route: '/crm/variant-stock'),
      (label: 'Discounts', route: '/crud/crm-discounts'),
    ],
  ),
  ErpModuleGroup(
    title: 'Gift Cards',
    moduleKey: 'gift_cards',
    icon: Remix.gift_line,
    items: [
      (label: 'Vouchers', route: '/crud/vouchers'),
      (label: 'Voucher Styles', route: '/crud/voucher-styles'),
    ],
  ),
  ErpModuleGroup(
    title: 'Utilities',
    moduleKey: 'utilities',
    icon: Remix.tools_line,
    items: [
      (label: 'Barcode Utility', route: '/utilities/barcode'),
    ],
  ),
  ErpModuleGroup(
    title: 'User Management',
    moduleKey: 'user_management',
    icon: Remix.shield_user_line,
    items: [
      (label: 'User Rights', route: '/users/rights'),
      (label: 'User Creation', route: '/users/create'),
    ],
  ),
  ErpModuleGroup(
    title: 'Settings & Webhooks',
    moduleKey: 'settings',
    icon: Remix.settings_3_line,
    items: [
      (label: 'WhatsApp Configuration', route: '/settings/whatsapp_config'),
      (label: 'Integrations', route: '/settings/integrations'),
      (label: 'Email Configuration', route: '/settings/email_config'),
      (label: 'Report Scheduler', route: '/settings/report_scheduler'),
      (label: 'POS Settings', route: '/settings/pos_settings'),
      (label: 'Webhooks', route: '/settings/webhooks'),
    ],
  ),
  ErpModuleGroup(
    title: 'HK E-Commerce',
    moduleKey: 'ecommerce',
    icon: Remix.global_line,
    items: [
      (label: 'Online Orders', route: '/ecommerce/orders'),
      (label: 'Live Products', route: '/inventory/products'),
    ],
  ),
  ErpModuleGroup(
    title: 'Manage',
    moduleKey: 'manage',
    icon: Remix.equalizer_line,
    items: [
      (label: 'Manual Barcode Entry', route: '/manage/barcode'),
      (label: 'Manual Product Entry', route: '/inventory/products'),
      (label: 'MRP Change', route: '/manage/mrp'),
      (label: 'Barcode Commission', route: '/manage/commission'),
    ],
  ),
];
