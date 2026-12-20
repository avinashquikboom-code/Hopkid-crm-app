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
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/pos', builder: (_, _) => const MobilePosScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const DashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/inventory', builder: (_, _) => const ProductsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/orders', builder: (_, _) => const InvoicesScreen(title: 'Orders & Invoices'))],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/reports', builder: (_, _) => const ReportsScreen())],
          ),
        ],
      ),
      GoRoute(path: '/more', builder: (_, _) => const MoreModulesScreen()),
      GoRoute(
        path: '/crud/:slug',
        builder: (_, state) => GenericCrudScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(path: '/inventory/products', builder: (_, _) => const ProductsScreen()),
      GoRoute(path: '/inventory/stock-verification', builder: (_, _) => const StockVerificationScreen()),
      GoRoute(path: '/contacts/customers', builder: (_, _) => const CustomersScreen()),
      GoRoute(path: '/contacts/suppliers', builder: (_, _) => const SuppliersScreen()),
      GoRoute(path: '/purchase/list', builder: (_, _) => const PurchaseListScreen()),
      GoRoute(path: '/purchase/returns', builder: (_, _) => const PurchaseReturnListScreen()),
      GoRoute(path: '/stock-transfer/list', builder: (_, _) => const StockTransferListScreen()),
      GoRoute(path: '/stock-transfer/requests', builder: (_, _) => const StockRequestsScreen()),
      GoRoute(path: '/stock-transfer/approvals', builder: (_, _) => const StockRequestsScreen(approvalMode: true)),
      GoRoute(path: '/sales/invoices', builder: (_, _) => const InvoicesScreen()),
      GoRoute(path: '/pos/registers', builder: (_, _) => const SalesRegistersScreen()),
      GoRoute(path: '/pos/exchanges', builder: (_, _) => const SalesExchangesScreen()),
      GoRoute(
        path: '/payments/expenses',
        builder: (_, _) => const ExpensesScreen(),
      ),
      GoRoute(
        path: '/payments/:type',
        builder: (_, state) => PaymentTransactionsScreen(txnType: state.pathParameters['type']!),
      ),
      GoRoute(path: '/crm/variant-stock', builder: (_, _) => const VariantStockScreen()),
      GoRoute(path: '/utilities/barcode', builder: (_, _) => const BarcodeUtilityScreen()),
      GoRoute(path: '/users/create', builder: (_, _) => const UsersScreen()),
      GoRoute(path: '/users/rights', builder: (_, _) => const UsersScreen(rightsMode: true)),
      GoRoute(path: '/settings/webhooks', builder: (_, _) => const WebhooksScreen()),
      GoRoute(
        path: '/settings/:key',
        builder: (_, state) => SettingsConfigScreen(settingKey: state.pathParameters['key']!),
      ),
      GoRoute(path: '/ecommerce/orders', builder: (_, _) => const EcomOrdersScreen()),
      GoRoute(
        path: '/manage/:mode',
        builder: (_, state) => ManageVariantOpsScreen(mode: state.pathParameters['mode']!),
      ),
    ],
  );
});
