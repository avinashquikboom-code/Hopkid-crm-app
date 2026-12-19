import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/authentication/auth_provider.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/splash_screen.dart';
import '../../features/contacts/contacts_screens.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/inventory/products_screen.dart';
import '../../features/more/more_modules_screen.dart';
import '../../features/pos/mobile_pos_screen.dart';
import '../../features/purchase/purchase_screens.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/sales/sales_and_payments_screens.dart';
import '../../features/settings/admin_modules_screens.dart';
import '../../features/stock_transfer/stock_transfer_screens.dart';
import '../widgets/generic_crud_screen.dart';
import '../widgets/main_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (auth.isLoading) {
        return loc == '/splash' ? null : '/splash';
      }
      if (!auth.isAuthenticated) {
        return loc == '/login' ? null : '/login';
      }
      if (loc == '/splash' || loc == '/login') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/pos', builder: (_, __) => const MobilePosScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, __) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/inventory', builder: (_, __) => const ProductsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/orders', builder: (_, __) => const InvoicesScreen(title: 'Orders & Invoices'))],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/reports', builder: (_, __) => const ReportsScreen())],
          ),
        ],
      ),
      GoRoute(path: '/more', builder: (_, __) => const MoreModulesScreen()),
      GoRoute(
        path: '/crud/:slug',
        builder: (_, state) => GenericCrudScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(path: '/inventory/products', builder: (_, __) => const ProductsScreen()),
      GoRoute(path: '/inventory/stock-verification', builder: (_, __) => const StockVerificationScreen()),
      GoRoute(path: '/contacts/customers', builder: (_, __) => const CustomersScreen()),
      GoRoute(path: '/contacts/suppliers', builder: (_, __) => const SuppliersScreen()),
      GoRoute(path: '/purchase/list', builder: (_, __) => const PurchaseListScreen()),
      GoRoute(path: '/purchase/returns', builder: (_, __) => const PurchaseReturnListScreen()),
      GoRoute(path: '/stock-transfer/list', builder: (_, __) => const StockTransferListScreen()),
      GoRoute(path: '/stock-transfer/requests', builder: (_, __) => const StockRequestsScreen()),
      GoRoute(path: '/stock-transfer/approvals', builder: (_, __) => const StockRequestsScreen(approvalMode: true)),
      GoRoute(path: '/sales/invoices', builder: (_, __) => const InvoicesScreen()),
      GoRoute(path: '/pos/registers', builder: (_, __) => const SalesRegistersScreen()),
      GoRoute(path: '/pos/exchanges', builder: (_, __) => const SalesExchangesScreen()),
      GoRoute(
        path: '/payments/expenses',
        builder: (_, __) => const ExpensesScreen(),
      ),
      GoRoute(
        path: '/payments/:type',
        builder: (_, state) => PaymentTransactionsScreen(txnType: state.pathParameters['type']!),
      ),
      GoRoute(path: '/crm/variant-stock', builder: (_, __) => const VariantStockScreen()),
      GoRoute(path: '/utilities/barcode', builder: (_, __) => const BarcodeUtilityScreen()),
      GoRoute(path: '/users/create', builder: (_, __) => const UsersScreen()),
      GoRoute(path: '/users/rights', builder: (_, __) => const UsersScreen(rightsMode: true)),
      GoRoute(path: '/settings/webhooks', builder: (_, __) => const WebhooksScreen()),
      GoRoute(
        path: '/settings/:key',
        builder: (_, state) => SettingsConfigScreen(settingKey: state.pathParameters['key']!),
      ),
      GoRoute(path: '/ecommerce/orders', builder: (_, __) => const EcomOrdersScreen()),
      GoRoute(
        path: '/manage/:mode',
        builder: (_, state) => ManageVariantOpsScreen(mode: state.pathParameters['mode']!),
      ),
    ],
  );
});
