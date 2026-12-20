import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hopkid_crm_app/core/theme/app_theme.dart';
import 'package:hopkid_crm_app/features/authentication/login_screen.dart';
import 'package:hopkid_crm_app/main.dart';

void main() {
  testWidgets('HopkidCrmApp renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HopkidCrmApp()));
    await tester.pump();
    expect(find.byType(HopkidCrmApp), findsOneWidget);
  });

  testWidgets('LoginScreen renders TextFormFields with MaterialLocalizations', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Username or Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
