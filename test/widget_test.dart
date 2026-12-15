import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:pry_prueba_segundop/main.dart';
import 'package:pry_prueba_segundop/viewmodels/acceso_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notificationsChannel =
      MethodChannel('dexterous.com/flutter/local_notifications');
  String? notificacionMostrada;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    notificacionMostrada = null;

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
        .setMockMethodCallHandler(notificationsChannel, null);
  });

  testWidgets(
      'Valida codigo incorrecto, bloqueo, acceso, notificacion y cierre de sesion',
      (WidgetTester tester) async {
    final vm = AccesoViewModel();

    await tester.pumpWidget(
      ChangeNotifierProvider<AccesoViewModel>.value(
        value: vm,
        child: const MiApp(),
      ),
    );

    expect(find.text('Iniciar sesión'), findsOneWidget);

    // 1. Validar bloqueo tras 3 intentos fallidos
    for (int i = 1; i <= 3; i++) {
      await tester.enterText(find.byType(TextField), '0000');
      await tester.tap(find.text('Ingresar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Intento $i de 3'),
          i < 3 ? findsWidgets : findsNothing);
    }

    expect(vm.bloqueado, isTrue);
    expect(find.text('Reiniciar intentos'), findsOneWidget);

    // 2. Reiniciar intentos
    await tester.tap(find.text('Reiniciar intentos'));
    await tester.pumpAndSettle();
    expect(vm.bloqueado, isFalse);

    // 3. Validar codigo correcto y navegar a reconocimiento facial
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Ingresar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Reconocimiento facial'), findsOneWidget);

    // 4. Completar acceso y verificar notificacion local + pantalla principal
    await vm.completarAcceso(conRostro: true);
    expect(
      notificacionMostrada,
      'Inicio de sesión exitoso. Bienvenido a la aplicación',
    );
    expect(vm.autenticado, isTrue);
    expect(vm.rostroVerificado, isTrue);

    // 5. Cerrar sesion
    vm.cerrarSesion();
    expect(vm.autenticado, isFalse);
    expect(vm.codigoValidado, isFalse);
    expect(vm.rostroVerificado, isFalse);
  });
}
