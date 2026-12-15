import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pry_prueba_segundop/main.dart';
import 'package:pry_prueba_segundop/modelos/acceso_modelo.dart';
import 'package:pry_prueba_segundop/viewmodels/acceso_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const localAuthChannel = MethodChannel('plugins.flutter.io/local_auth');
  const notificationsChannel =
      MethodChannel('dexterous.com/flutter/local_notifications');

  String? notificacionMostrada;
  bool autenticarBiometriaResultado = true;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    notificacionMostrada = null;
    autenticarBiometriaResultado = true;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(localAuthChannel, (MethodCall call) async {
      switch (call.method) {
        case 'getAvailableBiometrics':
          return <String>['face'];
        case 'isDeviceSupported':
          return true;
        case 'authenticate':
          return autenticarBiometriaResultado;
        default:
          return null;
      }
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notificationsChannel,
            (MethodCall call) async {
      switch (call.method) {
        case 'initialize':
          return true;
        case 'requestNotificationsPermission':
          return true;
        case 'show':
          final args = call.arguments as Map<dynamic, dynamic>?;
          notificacionMostrada = args?['body'] as String?;
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(localAuthChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notificationsChannel, null);
  });

  testWidgets(
      'Valida codigo incorrecto, bloqueo, autenticacion facial, notificacion y cierre de sesion',
      (WidgetTester tester) async {
    final vm = AccesoViewModel();

    await tester.pumpWidget(
      ChangeNotifierProvider<AccesoViewModel>.value(
        value: vm,
        child: const MiApp(),
      ),
    );

    expect(find.text('Control de Acceso Seguro'), findsOneWidget);
    expect(find.text('Intentos fallidos: 0 / 3'), findsOneWidget);

    // 1. Ingresar codigo incorrecto 3 veces para comprobar control de intentos
    for (int i = 1; i <= 3; i++) {
      await tester.enterText(find.byType(TextField), '0000');
      await tester.tap(find.text('Validar e ingresar'));
      await tester.pumpAndSettle();
      expect(find.text('Intentos fallidos: $i / 3'), findsOneWidget);
    }

    expect(vm.estado, EstadoAutenticacion.bloqueado);
    expect(find.text('Reiniciar intentos'), findsOneWidget);

    // 2. Reiniciar intentos
    await tester.tap(find.text('Reiniciar intentos'));
    await tester.pumpAndSettle();
    expect(vm.estado, EstadoAutenticacion.inicial);
    expect(find.text('Intentos fallidos: 0 / 3'), findsOneWidget);

    // 3. Ingresar codigo correcto, validar biometria facial y acceder a la pantalla principal
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Validar e ingresar'));
    await tester.pumpAndSettle();

    expect(find.text('Pantalla Principal'), findsOneWidget);
    expect(
      find.text('Inicio de sesión exitoso. Bienvenido a la aplicación'),
      findsWidgets,
    );
    expect(
      notificacionMostrada,
      'Inicio de sesión exitoso. Bienvenido a la aplicación',
    );
    expect(vm.biometriaValidada, isTrue);

    // Esperar a que desaparezca el SnackBar de bienvenida y cerrar sesion
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Control de Acceso Seguro'), findsOneWidget);
    expect(vm.estado, EstadoAutenticacion.inicial);
  });
}
