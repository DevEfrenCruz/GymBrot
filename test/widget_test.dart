import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gym_brot/main.dart';
import 'package:gym_brot/providers/auth_provider.dart';
import 'package:gym_brot/providers/routine_provider.dart';
import 'package:gym_brot/providers/progress_provider.dart';
import 'package:gym_brot/controllers/data_controller.dart';
import 'package:gym_brot/views/login.dart';

void main() {
  testWidgets('GymBrot arranca en LoginScreen cuando no hay sesión activa',
      (WidgetTester tester) async {
    // Simula almacenamiento local vacío sin token JWT
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => RoutineProvider()),
          ChangeNotifierProvider(create: (_) => ProgressProvider()),
          ChangeNotifierProvider(create: (_) => DataController()),
        ],
        child: const MyApp(),
      ),
    );

    // Espera a que termine _checkAuthStatus() y se renderice LoginScreen
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });
}